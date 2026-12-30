<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\AuthRequest;
use App\Http\Resources\MeResource;
use App\Models\AuthCode;
use App\Models\User;
use App\Services\AuthCodeService;
use App\Support\ApiException;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;
use Throwable;

use function Illuminate\Support\defer;

class AuthController extends Controller
{
    public function __construct(private readonly AuthCodeService $codes) {}

    public function register(AuthRequest $request): JsonResponse
    {
        try {
            $user = User::create($request->safe()->only(['email', 'password']));
        } catch (UniqueConstraintViolationException) {
            throw ValidationException::withMessages(['email' => __('validation.unique', ['attribute' => 'email'])]);
        }

        try {
            $this->codes->issue($user, AuthCode::VERIFY_EMAIL);
        } catch (Throwable $e) {
            // The account exists; the user can resend from the verification screen.
            report($e);
        }

        return $this->session($user, $request, 201);
    }

    public function login(AuthRequest $request): JsonResponse
    {
        $user = User::where('email', $request->validated('email'))->first();
        $password = $request->validated('password');

        if (! $user) {
            Hash::make($password); // Similar timing for unknown emails.
        }
        if (! $user || ! Hash::check($password, $user->password)) {
            throw new ApiException(401, 'invalid_credentials', 'The email or password is incorrect.');
        }
        if (! $user->isActive()) {
            throw new ApiException(403, 'account_restricted', 'This account is restricted. Contact support for help.');
        }

        return $this->session($user, $request, 200);
    }

    public function logout(Request $request): Response
    {
        $request->user()->currentAccessToken()->delete();

        return response()->noContent();
    }

    public function forgotPassword(AuthRequest $request): JsonResponse
    {
        $email = $request->validated('email');

        // Runs after the response so timing doesn't reveal whether the account exists.
        defer(function () use ($email) {
            $user = User::where('email', $email)->first();
            if ($user?->isActive()) {
                $this->codes->issue($user, AuthCode::RESET_PASSWORD);
            }
        });

        return response()->json(['data' => ['message' => 'If an account uses that email, we sent a reset code.']], 202);
    }

    public function resetPassword(AuthRequest $request): Response
    {
        $user = User::where('email', $request->validated('email'))->first();

        if (! $user?->isActive() || ! $this->codes->consume($user, AuthCode::RESET_PASSWORD, $request->validated('code'))) {
            throw $this->invalidCode();
        }

        DB::transaction(function () use ($user, $request) {
            $user->forceFill([
                'password' => $request->validated('password'),
                'email_verified_at' => $user->email_verified_at ?? now(),
            ])->save();
            $user->tokens()->delete();
        });

        return response()->noContent();
    }

    public function verifyEmail(AuthRequest $request): MeResource
    {
        $user = $request->user();

        if (! $user->hasVerifiedEmail()) {
            if (! $this->codes->consume($user, AuthCode::VERIFY_EMAIL, $request->validated('code'))) {
                throw $this->invalidCode();
            }
            $user->markEmailAsVerified();
        }

        return new MeResource($user);
    }

    public function resendVerification(Request $request): JsonResponse
    {
        $user = $request->user();

        if (! $user->hasVerifiedEmail() && ! $this->codes->issue($user, AuthCode::VERIFY_EMAIL)) {
            throw new ApiException(429, 'code_recently_sent', 'We just sent a code. Wait a minute before asking for another.');
        }

        return response()->json(['data' => ['message' => 'We sent a new code.']], 202);
    }

    private function session(User $user, AuthRequest $request, int $status): JsonResponse
    {
        $token = $user->createToken($request->validated('device_name', 'mobile'));

        return response()->json(['data' => [
            'token' => $token->plainTextToken,
            'user' => (new MeResource($user))->resolve($request),
        ]], $status);
    }

    private function invalidCode(): ApiException
    {
        $message = 'That code is incorrect or has expired.';

        return new ApiException(422, 'invalid_code', $message, ['code' => $message]);
    }
}
