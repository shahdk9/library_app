<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class TelegramBot
{
    public function sendCode(string $mobile, string $code): bool
    {
        $chatId = User::where('mobile', $mobile)->value('telegram_chat_id');

        if (! config('services.telegram.token') || ! $chatId) {
            return false;
        }

        return $this->sendMessage(
            $chatId,
            "كود تغيير كلمة السر: {$code}\nصالح لمدة 5 دقائق، لا تعطيه لأحد."
        );
    }

    public function getUpdates(int $offset): array
    {
        return $this->call('getUpdates', [
            'offset' => $offset,
            'timeout' => 25,
            'allowed_updates' => ['message'],
        ], 35);
    }

    public function handleUpdate(array $update): void
    {
        $message = $update['message'] ?? null;

        if (! $message || $message['chat']['type'] !== 'private') {
            return;
        }

        $chatId = $message['chat']['id'];

        if (! isset($message['contact'])) {
            $this->askForNumber($chatId);

            return;
        }

        if (($message['contact']['user_id'] ?? null) !== $message['from']['id']) {
            $this->sendMessage($chatId, 'لازم تشارك رقمك أنت، من الزر الموجود تحت.');

            return;
        }

        $this->linkUser($chatId, $message['contact']['phone_number']);
    }

    private function askForNumber(int $chatId): void
    {
        $this->sendMessage($chatId, 'أهلاً بك في كتابي! اضغط الزر لربط رقمك، حتى يصلك كود تغيير كلمة السر هنا.', [
            'keyboard' => [[['text' => 'مشاركة رقمي', 'request_contact' => true]]],
            'resize_keyboard' => true,
            'one_time_keyboard' => true,
        ]);
    }

    private function linkUser(int $chatId, string $phoneNumber): void
    {
        $mobile = preg_replace('/^\+?963/', '0', $phoneNumber);
        $user = User::where('mobile', $mobile)->first();

        if (! $user) {
            $this->sendMessage($chatId, 'لا يوجد حساب بهذا الرقم. أنشئ حساباً في التطبيق أولاً، ثم شارك رقمك مرة ثانية.');

            return;
        }

        DB::transaction(function () use ($user, $chatId) {
            User::where('telegram_chat_id', $chatId)->update(['telegram_chat_id' => null]);

            $user->forceFill(['telegram_chat_id' => $chatId])->save();
        });

        $this->sendMessage($chatId, 'تم ربط رقمك بنجاح. سيصلك كود تغيير كلمة السر هنا.', [
            'remove_keyboard' => true,
        ]);
    }

    private function sendMessage(int $chatId, string $text, array $keyboard = []): bool
    {
        $data = ['chat_id' => $chatId, 'text' => $text];

        if ($keyboard) {
            $data['reply_markup'] = $keyboard;
        }

        $response = $this->call('sendMessage', $data);

        if (! $response['ok']) {
            Log::error('Telegram message was not sent.', ['error' => $response['description']]);
        }

        return $response['ok'];
    }

    private function call(string $method, array $data, int $timeout = 10): array
    {
        $token = config('services.telegram.token');

        try {
            $response = Http::timeout($timeout)
                ->post("https://api.telegram.org/bot{$token}/{$method}", $data);
        } catch (ConnectionException) {
            return ['ok' => false, 'error_code' => 0, 'description' => 'Telegram is unreachable.'];
        }

        return [
            'ok' => $response->json('ok') === true,
            'error_code' => $response->json('error_code') ?? $response->status(),
            'description' => $response->json('description') ?? 'Unknown error.',
            'result' => $response->json('result'),
        ];
    }
}
