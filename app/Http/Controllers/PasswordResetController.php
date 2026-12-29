<?php

namespace App\Http\Controllers;

use App\Http\Requests\ForgotPasswordRequest;
use App\Http\Requests\ResetPasswordRequest;
use App\Models\PasswordResetCode;
use App\Models\User;
use App\Services\CodeSender;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Validation\ValidationException;

class PasswordResetController extends Controller
{
    public function sendCode(ForgotPasswordRequest $request, CodeSender $codeSender)
    {
        $mobile = $request->validated('mobile');

        if (! RateLimiter::attempt("forgot-password:{$mobile}", 1, fn () => true)) {
            return response()->json([
                'message' => 'Please wait a minute before asking for another code.',
            ], 429);
        }

        if (User::where('mobile', $mobile)->exists()) {
            $code = (string) random_int(100000, 999999);

            $resetCode = PasswordResetCode::updateOrCreate(
                ['mobile' => $mobile],
                ['code' => $code, 'attempts' => 0, 'expires_at' => now()->addMinutes(5)]
            );

            if (! $codeSender->send($mobile, $code)) {
                $resetCode->delete();

                return response()->json([
                    'message' => 'The code could not be sent. Please try again later.',
                ], 503);
            }
        }

        return response()->json([
            'message' => 'If this number is registered, a code was sent to it by SMS and Telegram.',
        ]);
    }

    public function reset(ResetPasswordRequest $request)
    {
        $data = $request->validated();

        $resetCode = PasswordResetCode::where('mobile', $data['mobile'])
            ->where('expires_at', '>', now())
            ->where('attempts', '<', 5)
            ->first();

        $resetCode?->increment('attempts');

        if (! $resetCode || ! Hash::check($data['code'], $resetCode->code)) {
            throw ValidationException::withMessages([
                'code' => 'The code is wrong or has expired.',
            ]);
        }

        DB::transaction(function () use ($data, $resetCode) {
            $user = User::where('mobile', $data['mobile'])->firstOrFail();

            $user->update(['password' => $data['password']]);

            $user->tokens()->delete();

            $resetCode->delete();
        });

        return response()->json([
            'message' => 'Password changed successfully. Please log in.',
        ]);
    }
}
