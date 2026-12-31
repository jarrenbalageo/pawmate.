<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\MeResource;
use App\Models\HealthRecord;
use App\Models\User;
use App\Services\VerificationService;
use App\Support\ApiException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class ConsentController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $consents = $request->user()->consents()
            ->latest('granted_at')
            ->paginate(50, ['type', 'policy_version', 'granted_at', 'withdrawn_at']);

        return response()->json($consents);
    }

    public function store(Request $request): MeResource
    {
        $versions = config('pawmate.policies.required') + config('pawmate.policies.optional');

        $data = $request->validate([
            'consents' => ['required', 'array', 'min:1', 'max:'.count($versions)],
            'consents.*.type' => ['required', 'string', 'distinct', Rule::in(array_keys($versions))],
            'consents.*.version' => ['required', 'string'],
        ]);

        foreach ($data['consents'] as $consent) {
            if ($versions[$consent['type']] !== $consent['version']) {
                throw new ApiException(409, 'policy_outdated', 'Our policies were updated. Review them and try again.');
            }
        }

        $user = $request->user();
        DB::transaction(function () use ($user, $data) {
            User::whereKey($user->id)->lockForUpdate()->first();
            foreach ($data['consents'] as $consent) {
                $user->consents()->firstOrCreate(
                    ['type' => $consent['type'], 'policy_version' => $consent['version'], 'withdrawn_at' => null],
                    ['granted_at' => now()],
                );
            }
        });

        return new MeResource($user);
    }

    public function destroy(Request $request, string $type, VerificationService $verifications): MeResource
    {
        if (! array_key_exists($type, config('pawmate.policies.optional'))) {
            throw new ApiException(422, 'consent_not_withdrawable', 'Only optional consents can be withdrawn here.');
        }

        $user = $request->user();
        DB::transaction(function () use ($user, $type, $verifications) {
            $user->consents()
                ->where('type', $type)
                ->whereNull('withdrawn_at')
                ->update(['withdrawn_at' => now()]);

            if ($type === 'health_records') {
                HealthRecord::whereIn('pet_id', $user->pets()->select('id'))->update(['share_summary' => false]);
                $verifications->cancelFor($user);
            }
        });

        return new MeResource($request->user());
    }
}
