<?php

namespace Tests\Feature;

use App\Models\Book;
use App\Models\BorrowRequest;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class BorrowRequestTest extends TestCase
{
    use RefreshDatabase;

    private function borrow(Book $book, int $quantity)
    {
        return $this->postJson('/api/borrow-requests', [
            'location' => 'Damascus',
            'books' => [
                ['id' => $book->id, 'quantity' => $quantity, 'due_date' => now()->addWeek()->toDateString()],
            ],
        ]);
    }

    public function test_borrower_can_request_books(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $book = Book::factory()->create(['quantity' => 3, 'price' => 10]);

        $this->borrow($book, 2)
            ->assertCreated()
            ->assertJsonPath('data.status', 'preparing')
            ->assertJsonPath('data.payment_status', 'unpaid')
            ->assertJsonPath('data.total_amount', 20);

        $this->assertSame(3, $book->fresh()->quantity);

        $this->borrow($book, 9)->assertJsonValidationErrors('books');
        $this->assertSame(1, BorrowRequest::count());
    }

    public function test_due_date_is_returned_as_it_was_sent(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->borrow(Book::factory()->create(), 1)
            ->assertCreated()
            ->assertJsonPath('data.items.0.due_date', now()->addWeek()->toDateString());
    }

    public function test_quantity_decreases_when_owner_sends_the_request(): void
    {
        $borrower = User::factory()->create();
        $book = Book::factory()->create(['quantity' => 3]);

        Sanctum::actingAs($borrower);
        $id = $this->borrow($book, 2)->json('data.id');
        $this->patchJson("/api/borrow-requests/{$id}/status", ['status' => 'sent'])->assertForbidden();

        BorrowRequest::find($id)->update(['payment_status' => 'paid']);
        $book->increment('reserved_quantity', 2);

        Sanctum::actingAs(User::factory()->owner()->create());
        $this->patchJson("/api/borrow-requests/{$id}/status", ['status' => 'sent'])
            ->assertOk()
            ->assertJsonPath('data.status', 'sent');
        $this->assertSame(1, $book->fresh()->quantity);
        $this->assertSame(0, $book->fresh()->reserved_quantity);

        Sanctum::actingAs($borrower);
        $this->patchJson("/api/borrow-requests/{$id}/receive")->assertOk()->assertJsonPath('data.status', 'received');
    }

    public function test_owner_sees_the_borrower_in_every_response(): void
    {
        $borrower = User::factory()->create();
        $user = ['id' => $borrower->id, 'name' => $borrower->name, 'mobile' => $borrower->mobile];

        Sanctum::actingAs($borrower);
        $id = $this->borrow(Book::factory()->create(), 1)->json('data.id');
        $this->getJson("/api/borrow-requests/{$id}")->assertOk()->assertJsonMissingPath('data.user');

        Sanctum::actingAs(User::factory()->owner()->create());
        $this->getJson('/api/borrow-requests')->assertOk()->assertJsonPath('data.0.user', $user);
        $this->getJson("/api/borrow-requests/{$id}")->assertOk()->assertJsonPath('data.user', $user);
        $this->patchJson("/api/borrow-requests/{$id}/status", ['status' => 'cancelled'])
            ->assertOk()
            ->assertJsonPath('data.user', $user);
    }

    public function test_borrower_sees_only_their_requests_and_owner_sees_all(): void
    {
        $book = Book::factory()->create();

        Sanctum::actingAs(User::factory()->create());
        $id = $this->borrow($book, 1)->json('data.id');

        Sanctum::actingAs(User::factory()->create());
        $this->getJson('/api/borrow-requests')->assertOk()->assertJsonCount(0, 'data');
        $this->getJson("/api/borrow-requests/{$id}")->assertForbidden();

        Sanctum::actingAs(User::factory()->owner()->create());
        $this->getJson('/api/borrow-requests')->assertJsonCount(1, 'data');
    }
}
