<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PetResource;
use App\Models\Pet;
use App\Services\PhotoStorage;
use App\Support\ApiException;
use App\Support\PetOptions;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Symfony\Component\HttpFoundation\StreamedResponse;

class PetDetailsController extends Controller
{
    public function __construct(private readonly PhotoStorage $photos) {}

    public function storePhoto(Request $request, string $pet): JsonResponse
    {
        $pet = PetController::editable($request, $pet);
        $request->validate(['photo' => PhotoStorage::rules()]);
        $this->ensurePhotoRoom($pet);

        $file = $request->file('photo');
        $full = $this->photos->store($file, "pets/{$pet->id}");
        $thumb = $this->photos->store($file, "pets/{$pet->id}", 400);

        try {
            DB::transaction(function () use ($pet, $full, $thumb) {
                Pet::whereKey($pet->id)->lockForUpdate()->first();
                $this->ensurePhotoRoom($pet);
                $photo = $pet->photos()->make([
                    'path' => $full,
                    'thumbnail_path' => $thumb,
                    'position' => ($pet->photos()->max('position') ?? -1) + 1,
                ]);
                if (app()->environment('local') && config('pawmate.photos.auto_approve')) {
                    $photo->moderation_status = 'approved';
                }
                $photo->save();
            });
        } catch (\Throwable $e) {
            $this->photos->delete($full, $thumb);
            throw $e;
        }

        return PetController::resource($pet)->response()->setStatusCode(201);
    }

    public function showPhoto(Request $request, string $pet, string $photo): StreamedResponse
    {
        $photo = PetController::owned($request, $pet)->photos()->findOrFail($photo);

        return $this->photos->response($request->query('size') === 'thumb' ? ($photo->thumbnail_path ?? $photo->path) : $photo->path);
    }

    public function destroyPhoto(Request $request, string $pet, string $photo): PetResource
    {
        $pet = PetController::editable($request, $pet);
        $photo = $pet->photos()->findOrFail($photo);
        $photo->delete();
        $this->photos->delete($photo->path, $photo->thumbnail_path);
        $pet->enforceCompleteness();

        return PetController::resource($pet);
    }

    public function putMode(Request $request, string $pet, string $mode): PetResource
    {
        $pet = PetController::editable($request, $pet);
        abort_unless(in_array($mode, PetOptions::MODES, true), 404);

        $data = $request->validate(['is_active' => ['sometimes', 'boolean'], 'share_details' => ['sometimes', 'boolean']] + PetOptions::detailRules($mode));
        if (array_key_exists('details', $data)) {
            $data['details'] = array_filter($data['details'], fn ($v) => $v !== null && $v !== []);
        }

        $record = $pet->modes()->firstOrNew(['mode' => $mode]);
        if (! $record->exists) {
            $record->is_active = true;
        }
        $record->fill($data)->save();

        return PetController::resource($pet);
    }

    public function destroyMode(Request $request, string $pet, string $mode): PetResource
    {
        $pet = PetController::editable($request, $pet);
        $pet->modes()->where('mode', $mode)->delete();
        $pet->enforceCompleteness();

        return PetController::resource($pet);
    }

    public function putLocation(Request $request, string $pet): PetResource
    {
        $pet = PetController::editable($request, $pet);
        $data = $request->validate([
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
        ]);
        $pet->setDiscoveryLocation((float) $data['latitude'], (float) $data['longitude']);

        return PetController::resource($pet);
    }

    private function ensurePhotoRoom(Pet $pet): void
    {
        $max = config('pawmate.pets.max_photos');
        if ($pet->photos()->count() >= $max) {
            throw new ApiException(422, 'photo_limit', "You can add up to {$max} photos.");
        }
    }
}
