<?php

namespace Tests\Feature;

use App\Models\Book;
use App\Models\BorrowRequest;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class NotificationTest extends TestCase
{
    use RefreshDatabase;

    private function order(User $user, Book $book, int $days = 7): BorrowRequest
    {
        Sanctum::actingAs($user);

        $id = $this->postJson('/api/borrow-requests', [
            'location' => 'Damascus',
            'books' => [
                ['id' => $book->id, 'quantity' => 1, 'due_date' => today()->addDays($days)->toDateString()],
            ],
        ])->assertCreated()->json('data.id');

        return BorrowRequest::find($id);
    }

    public function test_owner_is_notified_about_new_orders(): void
    {
        $owner = User::factory()->owner()->create();
        $borrower = User::factory()->create(['name' => 'Sara Ahmad']);
        $book = Book::factory()->create();

        $order = $this->order($borrower, $book);

        $this->postJson('/api/cart', ['book_id' => $book->id, 'quantity' => 1])->assertCreated();
        $this->postJson('/api/cart/checkout', [
            'location' => 'Damascus',
            'books' => [
                ['id' => $book->id, 'quantity' => 1, 'due_date' => today()->addWeek()->toDateString()],
            ],
        ])->assertCreated();

        $this->getJson('/api/notifications')->assertOk()->assertJsonCount(0, 'data');

        Sanctum::actingAs($owner);
        $this->getJson('/api/notifications')
            ->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('unread_count', 2)
            ->assertJsonPath('data.0.type', 'new_order')
            ->assertJsonPath('data.0.data.borrower_name', 'Sara Ahmad');
        $this->assertSame(
            1,
            $owner->notifications()->where('data->borrow_request_id', $order->id)->count()
        );
    }

    public function test_borrower_is_notified_when_the_order_is_sent(): void
    {
        $owner = User::factory()->owner()->create();
        $borrower = User::factory()->create();
        $book = Book::factory()->create();
        $order = $this->order($borrower, $book);

        $order->forceFill(['payment_status' => 'paid'])->save();
        $book->increment('reserved_quantity');

        Sanctum::actingAs($owner);
        $this->patchJson("/api/borrow-requests/{$order->id}/status", ['status' => 'sent'])->assertOk();

        Sanctum::actingAs($borrower);
        $this->getJson('/api/notifications')
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.type', 'order_sent')
            ->assertJsonPath('data.0.data.borrow_request_id', $order->id);
    }

    public function test_return_reminder_is_sent_once_for_books_due_soon(): void
    {
        $borrower = User::factory()->create();
        $book = Book::factory()->create(['name' => 'Clean Code', 'quantity' => 10]);

        $soon = $this->order($borrower, $book, 2);
        $later = $this->order($borrower, $book, 3);
        $preparing = $this->order($borrower, $book, 2);
        $returned = $this->order($borrower, $book, 2);

        foreach ([$soon, $later, $returned] as $order) {
            $order->update(['status' => 'received']);
        }

        $returned->items()->update(['returned_quantity' => 1]);

        $this->artisan('reminders:send')->expectsOutput('Reminders sent: 1')->assertSuccessful();
        $this->artisan('reminders:send')->expectsOutput('Reminders sent: 0')->assertSuccessful();

        $this->getJson('/api/notifications')
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.type', 'return_reminder')
            ->assertJsonPath('data.0.data.borrow_request_id', $soon->id)
            ->assertJsonPath('data.0.data.book_name', 'Clean Code')
            ->assertJsonPath('data.0.data.due_date', today()->addDays(2)->toDateString())
            ->assertJsonPath('data.0.data.days_left', 2);

        $this->travel(1)->days();
        $this->artisan('reminders:send')->expectsOutput('Reminders sent: 1')->assertSuccessful();
    }

    public function test_user_can_mark_only_their_own_notifications_as_read(): void
    {
        $this->getJson('/api/notifications')->assertUnauthorized();

        $owner = User::factory()->owner()->create();
        $borrower = User::factory()->create();
        $book = Book::factory()->create();

        $this->order($borrower, $book);
        $this->order($borrower, $book);
        $id = $owner->notifications()->value('id');

        $this->patchJson("/api/notifications/{$id}/read")->assertNotFound();

        Sanctum::actingAs($owner);
        $this->patchJson("/api/notifications/{$id}/read")->assertOk();
        $this->getJson('/api/notifications')->assertJsonPath('unread_count', 1);

        $this->patchJson('/api/notifications/read-all')->assertOk();
        $this->getJson('/api/notifications')->assertJsonPath('unread_count', 0)->assertJsonCount(2, 'data');
    }
}
