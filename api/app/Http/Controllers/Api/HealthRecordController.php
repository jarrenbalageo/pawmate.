<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PetResource;
use App\Models\HealthRecord;
use App\Models\Pet;
use App\Services\PhotoStorage;
use App\Services\VerificationService;
use App\Support\ApiException;
use App\Support\PetOptions;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\StreamedResponse;

class HealthRecordController extends Controller
{
    public function __construct(
        private readonly PhotoStorage $storage,
        private readonly VerificationService $verifications,
    ) {}

    public function store(Request $request, string $pet): JsonResponse
    {
        $pet = $this->writable($request, $pet);
        $data = $request->validate($this->rules('required'));
        if ($pet->healthRecords()->count() >= 50) {
            throw new ApiException(422, 'record_limit', 'This pet has reached the record limit.');
        }
        $pet->healthRecords()->create($data);

        return PetController::resource($pet)->response()->setStatusCode(201);
    }

    public function update(Request $request, string $record): PetResource
    {
        $record = $this->owned($request, $record);
        $data = $request->validate(['share_summary' => ['sometimes', 'boolean']] + $this->rules('sometimes'));
        if ($data === []) {
            $request->validate(['share_summary' => ['required', 'boolean']]);
        }

        // Hiding is always allowed; anything else needs consent and an editable pet.
        $onlyHiding = array_keys($data) === ['share_summary'] && ! $data['share_summary'];
        $pet = $onlyHiding ? PetController::owned($request, $record->pet_id) : $this->writable($request, $record->pet_id);

        $this->verifications->locked($record, function (HealthRecord $record) use ($data, $request) {
            $record->fill($data);
            $changed = $record->isDirty();
            $record->forceFill(['share_summary' => $data['share_summary'] ?? $record->share_summary])->save();
            if ($changed) {
                $this->verifications->reset($record, 'record_edited', $request->user()->id);
            }
        });

        return PetController::resource($pet);
    }

    public function destroy(Request $request, string $pet, string $record): PetResource
    {
        // Allowed without consent so owners can always remove their data.
        $pet = PetController::owned($request, $pet);
        $record = $pet->healthRecords()->findOrFail($record);
        $paths = $this->verifications->locked($record, function (HealthRecord $record) {
            $paths = $record->documents()->pluck('path')->all();
            $record->delete();

            return $paths;
        });
        $this->verifications->deleteFiles($paths);

        return PetController::resource($pet);
    }

    public function storeDocument(Request $request, string $record): JsonResponse
    {
        $record = $this->owned($request, $record);
        $pet = $this->writable($request, $record->pet_id);
        $request->validate(['photo' => PhotoStorage::rules()]);
        $this->ensureRoom($record);

        $path = $this->storage->store($request->file('photo'), "health/{$record->id}");
        $disk = config('pawmate.photos.disk');
        try {
            $this->verifications->locked($record, function (HealthRecord $record) use ($path, $disk, $request) {
                $this->ensureRoom($record);
                $record->documents()->create([
                    'disk' => $disk, 'path' => $path, 'mime_type' => 'image/jpeg',
                    'size_bytes' => Storage::disk($disk)->size($path),
                ]);
                $this->verifications->reset($record, 'document_added', $request->user()->id);
            });
        } catch (\Throwable $e) {
            $this->storage->delete($path);
            throw $e;
        }

        return PetController::resource($pet)->response()->setStatusCode(201);
    }

    public function showDocument(Request $request, string $record, string $document): StreamedResponse
    {
        $document = $this->owned($request, $record)->documents()->findOrFail($document);

        return $this->storage->response($document->path, 'private, no-store');
    }

    public function destroyDocument(Request $request, string $record, string $document): PetResource
    {
        $record = $this->owned($request, $record);
        $path = $this->verifications->locked($record, function (HealthRecord $record) use ($document, $request) {
            $document = $record->documents()->findOrFail($document);
            $document->delete();
            $this->verifications->reset($record, 'document_removed', $request->user()->id);

            return $document->path;
        });
        $this->storage->delete($path);

        return PetController::resource(PetController::owned($request, $record->pet_id));
    }

    public function requestVerification(Request $request, string $pet): JsonResponse
    {
        $pet = $this->writable($request, $pet);
        $id = $request->validate(['health_record_id' => ['required', 'uuid']])['health_record_id'];
        $this->verifications->submit($pet->healthRecords()->findOrFail($id), $request->user()->id);

        return PetController::resource($pet)->response()->setStatusCode(201);
    }

    private function rules(string $presence): array
    {
        return [
            'record_type' => [$presence, 'required', Rule::in(PetOptions::COMMON['record_type'])],
            'name' => [$presence, 'required', 'string', 'max:160'],
            'recorded_on' => ['nullable', 'date_format:Y-m-d', 'before_or_equal:today'],
            'issuer' => ['nullable', 'string', 'max:160'],
            'notes' => ['nullable', 'string', 'max:1000'],
        ];
    }

    private function owned(Request $request, string $id): HealthRecord
    {
        return HealthRecord::whereIn('pet_id', $request->user()->pets()->select('id'))->findOrFail($id);
    }

    private function writable(Request $request, string $petId): Pet
    {
        $pet = PetController::editable($request, $petId);
        if (! $request->user()->hasConsent('health_records')) {
            throw new ApiException(403, 'health_consent_required', 'Give consent before managing health records.');
        }

        return $pet;
    }

    private function ensureRoom(HealthRecord $record): void
    {
        $max = config('pawmate.pets.max_documents');
        if ($record->documents()->count() >= $max) {
            throw new ApiException(422, 'document_limit', "You can add up to {$max} documents per record.");
        }
    }
}
