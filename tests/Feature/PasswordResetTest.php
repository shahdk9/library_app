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

    protected function setUp(): void
    {
        parent::setUp();

        config(['services.textbee.key' => 'test-key']);
        Http::preventStrayRequests();
        Http::fake(fn () => Http::response([], $this->smsWorks ? 200 : 401));

        $this->user = User::factory()->create(['mobile' => '0911111111']);
    }

    private function askForCode(): string
    {
        $this->postJson('/api/forgot-password', ['mobile' => '0911111111'])->assertOk();

        preg_match('/\d{6}/', Http::recorded()->last()[0]['message'], $matches);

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

        Http::assertSent(fn ($request) => $request['recipients'] === ['+963911111111']
            && $request->hasHeader('x-api-key', 'test-key'));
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

    public function test_error_when_the_sms_cannot_be_sent(): void
    {
        $this->smsWorks = false;

        $this->postJson('/api/forgot-password', ['mobile' => '0911111111'])->assertStatus(503);
        $this->assertDatabaseEmpty('password_reset_codes');
    }
}
