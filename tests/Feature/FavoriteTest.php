<?php

namespace Tests\Feature;

use App\Models\Book;
use App\Models\Favorite;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class FavoriteTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_add_list_and_remove_favorites(): void
    {
        Sanctum::actingAs(User::factory()->create());
        [$first, $second] = Book::factory()->count(2)->create();

        $this->postJson("/api/favorites/{$first->id}")->assertCreated();
        $this->postJson("/api/favorites/{$second->id}")->assertCreated();

        $this->getJson('/api/favorites')
            ->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.id', $second->id)
            ->assertJsonPath('data.0.category.id', $second->category_id);

        $this->deleteJson("/api/favorites/{$first->id}")->assertOk();
        $this->getJson('/api/favorites')->assertJsonCount(1, 'data');
    }

    public function test_adding_the_same_book_twice_keeps_one_favorite(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $book = Book::factory()->create();

        $this->postJson("/api/favorites/{$book->id}")->assertCreated();
        $this->postJson("/api/favorites/{$book->id}")->assertOk();

        $this->assertSame(1, Favorite::count());
    }

    public function test_each_user_has_their_own_favorites(): void
    {
        $book = Book::factory()->create();

        Sanctum::actingAs(User::factory()->create());
        $this->postJson("/api/favorites/{$book->id}")->assertCreated();

        Sanctum::actingAs(User::factory()->create());
        $this->getJson('/api/favorites')->assertJsonCount(0, 'data');
        $this->deleteJson("/api/favorites/{$book->id}")->assertOk();

        $this->assertSame(1, Favorite::count());
    }

    public function test_guest_and_missing_book(): void
    {
        $this->getJson('/api/favorites')->assertUnauthorized();

        Sanctum::actingAs(User::factory()->create());
        $this->postJson('/api/favorites/999')->assertNotFound();
    }
}
