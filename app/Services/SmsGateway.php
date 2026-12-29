<?php

namespace App\Services;

use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class SmsGateway
{
    public function sendCode(string $mobile, string $code): bool
    {
        $key = config('services.textbee.key');

        if (! $key) {
            return false;
        }

        try {
            $response = Http::withHeaders(['x-api-key' => $key])
                ->timeout(10)
                ->post('https://api.textbee.dev/api/v1/gateway/send-sms', [
                    'recipients' => ['+963'.substr($mobile, 1)],
                    'message' => "Kitabi: {$code}",
                ]);
        } catch (ConnectionException $exception) {
            Log::error('textbee is unreachable.', ['error' => $exception->getMessage()]);

            return false;
        }

        if ($response->failed()) {
            Log::error('textbee rejected the message.', [
                'status' => $response->status(),
                'body' => $response->json(),
            ]);

            return false;
        }

        return true;
    }
}
