<?php

namespace Tests\Feature;

use App\Models\Book;
use App\Models\BorrowRequest;
use App\Models\BorrowRequestItem;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ReportTest extends TestCase
{
    use RefreshDatabase;

    private function borrow(Book $book, int $quantity, string $date, string $status, string $paymentStatus = 'paid'): void
    {
        $borrowRequest = BorrowRequest::create([
            'user_id' => User::factory()->create()->id,
            'status' => $status,
            'payment_status' => $paymentStatus,
            'location' => 'Damascus',
            'payment_method' => 'card',
        ]);
        $borrowRequest->forceFill(['created_at' => $date])->save();

        BorrowRequestItem::create([
            'borrow_request_id' => $borrowRequest->id,
            'book_id' => $book->id,
            'quantity' => $quantity,
            'due_date' => '2027-01-20',
            'unit_price' => $book->price,
        ]);
    }

    private function fillPeriod(): array
    {
        $novel = Book::factory()->create(['price' => 10]);
        $science = Book::factory()->create(['price' => 2.5]);

        $this->borrow($novel, 1, '2026-12-01 00:00:00', 'received');
        $this->borrow($science, 3, '2026-12-10 12:00:00', 'sent');
        $this->borrow($novel, 1, '2026-12-31 23:59:00', 'sent');
        $this->borrow($novel, 5, '2026-12-15 12:00:00', 'cancelled');
        $this->borrow($science, 4, '2026-12-15 12:00:00', 'preparing', 'unpaid');
        $this->borrow($novel, 9, '2026-11-30 23:59:00', 'received');
        $this->borrow($novel, 9, '2027-01-01 00:00:00', 'received');

        return [$novel, $science];
    }

    public function test_borrowed_books_report(): void
    {
        [$novel, $science] = $this->fillPeriod();
        Sanctum::actingAs(User::factory()->owner()->create());

        $this->getJson('/api/reports/borrowed-books?from=2026-12-01&to=2026-12-31')
            ->assertOk()
            ->assertJsonPath('data.total_borrowed', 5)
            ->assertJsonCount(2, 'data.books')
            ->assertJsonPath('data.books.0.id', $science->id)
            ->assertJsonPath('data.books.0.borrowed_quantity', 3)
            ->assertJsonPath('data.books.1.id', $novel->id)
            ->assertJsonPath('data.books.1.borrowed_quantity', 2);
    }

    public function test_borrow_requests_report(): void
    {
        $this->fillPeriod();
        Sanctum::actingAs(User::factory()->owner()->create());

        $this->getJson('/api/reports/borrow-requests?from=2026-12-01&to=2026-12-31')
            ->assertOk()
            ->assertJsonPath('data.total_requests', 5)
            ->assertJsonPath('data.by_status', ['preparing' => 1, 'sent' => 2, 'received' => 1, 'cancelled' => 1])
            ->assertJsonPath('data.paid_requests', 3)
            ->assertJsonPath('data.paid_amount', 27.5);
    }

    public function test_order_after_midnight_is_counted_in_the_new_day(): void
    {
        $this->travelTo(Carbon::parse('2027-01-01 01:30', 'Asia/Damascus'));
        $this->borrow(Book::factory()->create(), 1, now()->toDateTimeString(), 'sent');
        Sanctum::actingAs(User::factory()->owner()->create());

        $this->getJson('/api/reports/borrow-requests?from=2027-01-01&to=2027-01-01')
            ->assertOk()
            ->assertJsonPath('data.total_requests', 1);
    }

    public function test_empty_period_returns_zeros(): void
    {
        Sanctum::actingAs(User::factory()->owner()->create());

        $this->getJson('/api/reports/borrowed-books?from=2026-12-01&to=2026-12-31')
            ->assertOk()
            ->assertJsonPath('data.total_borrowed', 0)
            ->assertJsonPath('data.books', []);
        $this->getJson('/api/reports/borrow-requests?from=2026-12-01&to=2026-12-31')
            ->assertOk()
            ->assertJsonPath('data.total_requests', 0);
    }

    public function test_reports_need_an_owner_and_a_valid_period(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $this->getJson('/api/reports/borrowed-books?from=2026-12-01&to=2026-12-31')->assertForbidden();
        $this->getJson('/api/reports/borrow-requests?from=2026-12-01&to=2026-12-31')->assertForbidden();

        Sanctum::actingAs(User::factory()->owner()->create());
        $this->getJson('/api/reports/borrowed-books')->assertJsonValidationErrors(['from', 'to']);
        $this->getJson('/api/reports/borrow-requests?from=2026-12-31&to=2026-12-01')->assertJsonValidationErrors('to');
    }
}
