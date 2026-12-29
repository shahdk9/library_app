<?php

namespace Tests\Feature;

use App\Models\Book;
use App\Models\BorrowRequest;
use App\Models\Cart;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class CartTest extends TestCase
{
    use RefreshDatabase;

    private Book $book;

    protected function setUp(): void
    {
        parent::setUp();

        $this->book = Book::factory()->create(['quantity' => 3, 'price' => 10]);

        Sanctum::actingAs(User::factory()->create());
    }

    private function add(int $quantity)
    {
        return $this->postJson('/api/cart', ['book_id' => $this->book->id, 'quantity' => $quantity]);
    }

    private function checkout(int $quantity)
    {
        return $this->postJson('/api/cart/checkout', [
            'location' => 'Damascus',
            'books' => [
                ['id' => $this->book->id, 'quantity' => $quantity, 'due_date' => now()->addWeek()->toDateString()],
            ],
        ]);
    }

    public function test_user_can_fill_and_edit_the_cart(): void
    {
        $this->add(1)->assertCreated();
        $id = $this->add(1)->assertOk()->json('data.id');
        $this->add(2)->assertJsonValidationErrors('quantity');

        $this->getJson('/api/cart')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.quantity', 2)
            ->assertJsonPath('total_amount', 20);

        $this->patchJson("/api/cart/{$id}", ['quantity' => 3])->assertOk()->assertJsonPath('data.subtotal', 30);
        $this->patchJson("/api/cart/{$id}", ['quantity' => 4])->assertJsonValidationErrors('quantity');

        $this->deleteJson("/api/cart/{$id}")->assertOk();
        $this->assertSame(0, Cart::count());

        $this->add(1);
        $this->deleteJson('/api/cart')->assertOk();
        $this->assertSame(0, Cart::count());
    }

    public function test_checkout_creates_a_request_and_empties_the_cart(): void
    {
        $this->checkout(2)->assertJsonValidationErrors('cart');

        $this->add(2);
        $this->checkout(1)->assertJsonValidationErrors('cart');
        $this->assertSame(0, BorrowRequest::count());
        $this->assertSame(1, Cart::count());

        $this->checkout(2)
            ->assertCreated()
            ->assertJsonPath('data.status', 'preparing')
            ->assertJsonPath('data.total_amount', 20);
        $this->assertSame(0, Cart::count());
    }

    public function test_user_cannot_touch_the_cart_of_another_user(): void
    {
        $id = $this->add(1)->json('data.id');

        Sanctum::actingAs(User::factory()->create());
        $this->getJson('/api/cart')->assertJsonCount(0, 'data');
        $this->patchJson("/api/cart/{$id}", ['quantity' => 2])->assertForbidden();
        $this->deleteJson("/api/cart/{$id}")->assertForbidden();
        $this->deleteJson('/api/cart')->assertOk();

        $this->assertSame(1, Cart::count());
    }
}
