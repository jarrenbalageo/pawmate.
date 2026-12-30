<?php

namespace App\Support;

use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;
use Throwable;

class ApiError
{
    private const DEFAULTS = [
        401 => ['unauthenticated', 'Please log in to continue.'],
        403 => ['forbidden', "You don't have access to this."],
        404 => ['not_found', "We couldn't find that."],
        405 => ['method_not_allowed', 'That action is not supported.'],
        413 => ['payload_too_large', 'That upload is too large.'],
        429 => ['rate_limited', 'Too many attempts. Wait a moment and try again.'],
    ];

    public static function render(Throwable $e, Request $request): JsonResponse
    {
        $headers = $e instanceof HttpExceptionInterface ? $e->getHeaders() : [];
        $fields = [];

        if ($e instanceof ApiException) {
            [$status, $code, $message, $fields] = [$e->status, $e->errorCode, $e->getMessage(), $e->fields];
        } elseif ($e instanceof ValidationException) {
            $status = 422;
            $code = 'validation_failed';
            $message = 'Check the highlighted fields and try again.';
            $fields = array_map(fn (array $m) => $m[0], $e->errors());
        } else {
            $status = match (true) {
                $e instanceof AuthenticationException => 401,
                $e instanceof AuthorizationException => 403,
                $e instanceof HttpExceptionInterface => $e->getStatusCode(),
                default => 500,
            };
            [$code, $message] = self::DEFAULTS[$status]
                ?? ($status < 500
                    ? ['request_failed', "We couldn't process that request."]
                    : ['server_error', 'Something went wrong on our side. Try again shortly.']);
        }

        return response()->json(['error' => [
            'code' => $code,
            'message' => $message,
            'fields' => (object) $fields,
            'request_id' => $request->attributes->get('request_id'),
        ]], $status, $headers);
    }
}
