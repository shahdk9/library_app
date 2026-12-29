<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class PasswordResetTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    private bool $smsWorks = true;

    private bool $telegramWorks = true;

    protected function setUp(): void
    {
        parent::setUp();

        config(['services.textbee.key' => 'test-key', 'services.telegram.token' => 'test-token']);
        Http::preventStrayRequests();
        Http::fake([
            'api.textbee.dev/*' => fn () => Http::response([], $this->smsWorks ? 200 : 401),
            'api.telegram.org/*' => fn () => Http::response(['ok' => $this->telegramWorks]),
        ]);

        $this->user = User::factory()->create(['mobile' => '0911111111', 'telegram_chat_id' => 555]);
    }

    private function askForCode(): string
    {
        $this->postJson('/api/forgot-password', ['mobile' => '0911111111'])->assertOk();

        $request = Http::recorded()->last()[0];

        preg_match('/\d{6}/', $request['text'] ?? $request['message'], $matches);

        return $matches[0];
    }

    private function resetWith(string $code)
    {
        return $this->postJson('/api/reset-password', [
            'mobile' => '0911111111',
            'code' => $code,
            'password' => 'new-secret',
            'password_confirmation' => 'new-secret',
        ]);
    }

    public function test_password_can_be_reset_with_the_code(): void
    {
        $this->user->createToken('old phone');
        $code = $this->askForCode();

        Http::assertSent(fn ($request) => $request->url() === 'https://api.textbee.dev/api/v1/gateway/send-sms'
            && $request['recipients'] === ['+963911111111']
            && str_contains($request['message'], $code)
            && $request->hasHeader('x-api-key', 'test-key'));
        Http::assertSent(fn ($request) => $request->url() === 'https://api.telegram.org/bottest-token/sendMessage'
            && $request['chat_id'] === 555
            && str_contains($request['text'], $code));
        $this->assertDatabaseMissing('password_reset_codes', ['code' => $code]);

        $this->resetWith($code)->assertOk();

        $this->assertTrue(Hash::check('new-secret', $this->user->fresh()->password));
        $this->assertSame(0, $this->user->tokens()->count());

        $this->resetWith($code)->assertJsonValidationErrors('code');
    }

    public function test_code_expires_after_five_minutes(): void
    {
        $code = $this->askForCode();

        $this->travel(6)->minutes();

        $this->resetWith($code)->assertJsonValidationErrors('code');
    }

    public function test_code_stops_working_after_five_wrong_tries(): void
    {
        $code = $this->askForCode();
        $wrong = $code === '111111' ? '222222' : '111111';

        for ($i = 0; $i < 5; $i++) {
            $this->resetWith($wrong)->assertJsonValidationErrors('code');
        }

        $this->resetWith($code)->assertJsonValidationErrors('code');
    }

    public function test_only_one_code_per_minute(): void
    {
        $this->askForCode();

        $this->postJson('/api/forgot-password', ['mobile' => '0911111111'])->assertTooManyRequests();
    }

    public function test_unknown_number_gets_the_same_answer_and_no_code(): void
    {
        $this->postJson('/api/forgot-password', ['mobile' => '0999999999'])->assertOk();

        Http::assertNothingSent();
    }

    public function test_one_working_channel_is_enough(): void
    {
        $this->smsWorks = false;

        $this->resetWith($this->askForCode())->assertOk();
    }

    public function test_sms_alone_is_enough(): void
    {
        $this->telegramWorks = false;

        $this->resetWith($this->askForCode())->assertOk();
    }

    public function test_channel_without_a_key_is_skipped(): void
    {
        config(['services.textbee.key' => null]);

        $this->resetWith($this->askForCode())->assertOk();

        Http::assertSentCount(1);
    }

    public function test_only_sms_is_used_when_telegram_is_not_linked(): void
    {
        $this->user->forceFill(['telegram_chat_id' => null])->save();

        $this->resetWith($this->askForCode())->assertOk();

        Http::assertSentCount(1);
    }

    public function test_error_when_no_channel_works(): void
    {
        $this->smsWorks = false;
        $this->telegramWorks = false;

        $this->postJson('/api/forgot-password', ['mobile' => '0911111111'])->assertStatus(503);
        $this->assertDatabaseEmpty('password_reset_codes');
    }
}
