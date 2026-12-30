<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\MeResource;
use App\Models\OwnerProfile;
use App\Services\PhotoStorage;
use App\Support\ApiException;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ProfileController extends Controller
{
    public function __construct(private readonly PhotoStorage $photos) {}

    public function show(Request $request): MeResource
    {
        return new MeResource($request->user());
    }

    public function update(Request $request): MeResource
    {
        $user = $request->user();
        $required = $user->ownerProfile ? 'sometimes' : 'required';

        $data = $request->validate([
            'display_name' => [$required, 'required', 'string', 'min:2', 'max:80'],
            'city_or_service_area' => [$required, 'required', 'string', 'min:2', 'max:120'],
            'location_precision' => ['sometimes', Rule::in(['city', 'approximate'])],
        ]);

        $user->ownerProfile()->updateOrCreate([], $data);

        return new MeResource($user->load('ownerProfile'));
    }

    public function storePhoto(Request $request): MeResource
    {
        $profile = $this->profile($request);
        $request->validate(['photo' => PhotoStorage::rules()]);

        $old = $profile->photo_path;
        $profile->forceFill(['photo_path' => $this->photos->store($request->file('photo'), "owners/{$profile->user_id}", 800)])->save();
        $this->photos->delete($old);

        return new MeResource($request->user());
    }

    public function showPhoto(Request $request): StreamedResponse
    {
        return $this->photos->response($request->user()->ownerProfile?->photo_path);
    }

    public function destroyPhoto(Request $request): MeResource
    {
        $profile = $this->profile($request);
        $old = $profile->photo_path;
        $profile->forceFill(['photo_path' => null])->save();
        $this->photos->delete($old);

        return new MeResource($request->user());
    }

    private function profile(Request $request): OwnerProfile
    {
        return $request->user()->ownerProfile
            ?? throw new ApiException(409, 'profile_required', 'Set up your profile first.');
    }
}
