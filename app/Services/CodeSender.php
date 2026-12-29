<?php

namespace App\Services;

use Illuminate\Support\Facades\Log;

class CodeSender
{
    public function __construct(
        private SmsGateway $sms,
        private TelegramBot $telegram
    ) {}

    public function send(string $mobile, string $code): bool
    {
        $hasKeys = config('services.textbee.key') || config('services.telegram.token');

        if (! $hasKeys && app()->environment('local')) {
            Log::info("Password reset code for {$mobile}: {$code}");

            return true;
        }

        $sentBySms = $this->sms->sendCode($mobile, $code);
        $sentByTelegram = $this->telegram->sendCode($mobile, $code);

        return $sentBySms || $sentByTelegram;
    }
}
