<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class TelegramBotTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    protected function setUp(): void
    {
        parent::setUp();

        config(['services.telegram.token' => 'test-token']);
        Http::preventStrayRequests();

        $this->user = User::factory()->create(['mobile' => '0911111111']);
    }

    private function receive(array $message): void
    {
        Http::fake([
            '*/getUpdates' => Http::response(['ok' => true, 'result' => [[
                'update_id' => 1,
                'message' => $message + ['chat' => ['id' => 555, 'type' => 'private'], 'from' => ['id' => 555]],
            ]]]),
            '*/sendMessage' => Http::response(['ok' => true]),
        ]);

        $this->artisan('telegram:listen --once')->assertSuccessful();
    }

    public function test_start_shows_the_share_number_button(): void
    {
        $this->receive(['text' => '/start']);

        Http::assertSent(fn ($request) => str_ends_with($request->url(), '/sendMessage')
            && $request['chat_id'] === 555
            && $request['reply_markup']['keyboard'][0][0]['request_contact'] === true);
    }

    public function test_sharing_a_number_links_the_user(): void
    {
        $old = User::factory()->create(['telegram_chat_id' => 555]);

        $this->receive(['contact' => ['phone_number' => '963911111111', 'user_id' => 555]]);

        $this->assertEquals(555, $this->user->fresh()->telegram_chat_id);
        $this->assertNull($old->fresh()->telegram_chat_id);
    }

    public function test_number_with_a_plus_sign_is_accepted(): void
    {
        $this->receive(['contact' => ['phone_number' => '+963911111111', 'user_id' => 555]]);

        $this->assertEquals(555, $this->user->fresh()->telegram_chat_id);
    }

    public function test_user_cannot_link_the_number_of_someone_else(): void
    {
        $this->receive(['contact' => ['phone_number' => '963911111111', 'user_id' => 777]]);
        $this->assertNull($this->user->fresh()->telegram_chat_id);

        $this->receive(['contact' => ['phone_number' => '963911111111']]);
        $this->assertNull($this->user->fresh()->telegram_chat_id);
    }

    public function test_number_without_an_account_is_not_linked(): void
    {
        $this->receive(['contact' => ['phone_number' => '963999999999', 'user_id' => 555]]);

        $this->assertDatabaseMissing('users', ['telegram_chat_id' => 555]);
        Http::assertSentCount(2);
    }

    public function test_command_stops_when_the_token_is_missing_or_wrong(): void
    {
        config(['services.telegram.token' => null]);
        $this->artisan('telegram:listen')->assertFailed();

        config(['services.telegram.token' => 'wrong']);
        Http::fake(['*' => Http::response(['ok' => false, 'error_code' => 401, 'description' => 'Unauthorized'], 401)]);
        $this->artisan('telegram:listen')->assertFailed();
    }
}
