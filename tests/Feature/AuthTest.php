<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    private array $data = [
        'name' => 'Sara',
        'mobile' => '0911111111',
        'password' => 'secret123',
        'password_confirmation' => 'secret123',
    ];

    public function test_user_can_register_with_mobile(): void
    {
        $this->postJson('/api/register', $this->data)
            ->assertCreated()
            ->assertJsonPath('data.mobile', '0911111111')
            ->assertJsonPath('data.role', 'borrower')
            ->assertJsonStructure(['token'])
            ->assertJsonMissingPath('data.password');

        $this->assertNotSame('secret123', User::first()->password);
    }

    public function test_user_cannot_register_as_owner(): void
    {
        $this->postJson('/api/register', [...$this->data, 'role' => 'owner'])->assertCreated();

        $this->assertSame('borrower', User::first()->role);
    }

    public function test_register_rejects_bad_data(): void
    {
        User::factory()->create(['mobile' => '0911111111']);

        $this->postJson('/api/register', $this->data)->assertJsonValidationErrors('mobile');
        $this->postJson('/api/register', [...$this->data, 'mobile' => '12345'])->assertJsonValidationErrors('mobile');
        $this->postJson('/api/register', [...$this->data, 'password_confirmation' => 'other'])->assertJsonValidationErrors('password');
    }

    public function test_login_and_logout(): void
    {
        User::factory()->create(['mobile' => '0911111111', 'password' => 'secret123']);

        $this->postJson('/api/login', ['mobile' => '0911111111', 'password' => 'wrong'])->assertUnauthorized();

        $token = $this->postJson('/api/login', ['mobile' => '0911111111', 'password' => 'secret123'])
            ->assertOk()
            ->json('token');

        $this->withToken($token)->getJson('/api/me')->assertOk()->assertJsonPath('data.mobile', '0911111111');
        $this->withToken($token)->postJson('/api/logout')->assertOk();

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/me')->assertUnauthorized();
    }

    public function test_guest_gets_401(): void
    {
        $this->getJson('/api/me')->assertUnauthorized();
        $this->get('/api/borrow-requests')->assertUnauthorized();
    }

    public function test_register_needs_all_fields_and_a_long_password(): void
    {
        $this->postJson('/api/register', [])->assertJsonValidationErrors(['name', 'mobile', 'password']);

        $this->postJson('/api/register', [...$this->data, 'password' => 'short', 'password_confirmation' => 'short'])
            ->assertJsonValidationErrors('password');

        $this->assertDatabaseCount('users', 0);
    }

    public function test_token_from_register_works_directly(): void
    {
        $token = $this->postJson('/api/register', $this->data)->json('token');

        $this->withToken($token)->getJson('/api/me')->assertOk()->assertJsonPath('data.name', 'Sara');
    }

    public function test_login_returns_the_role(): void
    {
        User::factory()->owner()->create(['mobile' => '0900000000', 'password' => 'secret123']);

        $this->postJson('/api/login', ['mobile' => '0900000000', 'password' => 'secret123'])
            ->assertOk()
            ->assertJsonPath('data.role', 'owner')
            ->assertJsonMissingPath('data.password');
    }

    public function test_login_needs_mobile_and_password(): void
    {
        $this->postJson('/api/login', [])->assertJsonValidationErrors(['mobile', 'password']);
    }

    public function test_wrong_number_and_wrong_password_get_the_same_answer(): void
    {
        User::factory()->create(['mobile' => '0911111111', 'password' => 'secret123']);

        $wrongPassword = $this->postJson('/api/login', ['mobile' => '0911111111', 'password' => 'wrong']);
        $wrongNumber = $this->postJson('/api/login', ['mobile' => '0999999999', 'password' => 'secret123']);

        $wrongPassword->assertUnauthorized();
        $wrongNumber->assertUnauthorized();
        $this->assertSame($wrongPassword->json(), $wrongNumber->json());
    }

    public function test_login_is_blocked_after_ten_tries_in_a_minute(): void
    {
        $data = ['mobile' => '0911111111', 'password' => 'wrong'];

        for ($i = 0; $i < 10; $i++) {
            $this->postJson('/api/login', $data)->assertUnauthorized();
        }

        $this->postJson('/api/login', $data)->assertTooManyRequests();

        $this->travel(61)->seconds();
        $this->postJson('/api/login', $data)->assertUnauthorized();
    }

    public function test_logout_only_affects_the_current_device(): void
    {
        $user = User::factory()->create();
        $phone = $user->createToken('mobile')->plainTextToken;
        $tablet = $user->createToken('mobile')->plainTextToken;

        $this->withToken($phone)->postJson('/api/logout')->assertOk();

        $this->app['auth']->forgetGuards();
        $this->withToken($phone)->getJson('/api/me')->assertUnauthorized();

        $this->app['auth']->forgetGuards();
        $this->withToken($tablet)->getJson('/api/me')->assertOk();
    }

    public function test_logout_needs_a_valid_token(): void
    {
        $this->postJson('/api/logout')->assertUnauthorized();
        $this->withToken('fake-token')->postJson('/api/logout')->assertUnauthorized();
    }
}
