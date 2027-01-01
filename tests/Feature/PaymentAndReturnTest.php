<?php

namespace Tests\Feature;

use App\Models\Book;
use App\Models\BorrowRequest;
use App\Models\TestCard;
use App\Models\User;
use Database\Seeders\TestCardSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class PaymentAndReturnTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(TestCardSeeder::class);
    }

    private function cardBalance(string $cardNumber): string
    {
        return TestCard::where('card_number', $cardNumber)->value('balance');
    }

    private function borrow(Book $book, int $quantity): array
    {
        return $this->postJson('/api/borrow-requests', [
            'location' => 'Damascus',
            'books' => [
                ['id' => $book->id, 'quantity' => $quantity, 'due_date' => now()->addWeek()->toDateString()],
            ],
        ])->assertCreated()->json('data');
    }

    private function pay(string $url, string $cardNumber, string $expiryDate = '12/30', string $cvv = '123')
    {
        $paymentId = $this->postJson("{$url}/payments")->assertCreated()->json('payment.id');

        return $this->postJson("{$url}/payments/{$paymentId}/complete", [
            'card_holder' => 'Sara Ahmad',
            'card_number' => $cardNumber,
            'expiry_date' => $expiryDate,
            'cvv' => $cvv,
        ]);
    }

    public function test_failed_card_keeps_request_unpaid_until_a_successful_payment(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $id = $this->borrow(Book::factory()->create(['price' => 20]), 1)['id'];
        $url = "/api/borrow-requests/{$id}";

        $this->pay($url, '4000000000000002')->assertOk()->assertJsonPath('result', 'declined');
        $this->pay($url, '4000000000009995')->assertOk()->assertJsonPath('result', 'insufficient_funds');
        $this->pay($url, '4242424242424242', '01/20')->assertOk()->assertJsonPath('result', 'expired_card');
        $this->getJson($url)->assertJsonPath('data.payment_status', 'unpaid');

        $this->pay($url, '4242424242424242')->assertOk()->assertJsonPath('result', 'successful');
        $this->getJson($url)->assertJsonPath('data.payment_status', 'paid');
    }

    public function test_card_balance_decreases_until_it_runs_out(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $book = Book::factory()->create(['price' => 20.25, 'quantity' => 10]);
        $card = '4242424242424242';

        foreach (['59.50', '19.00'] as $balance) {
            $id = $this->borrow($book, 2)['id'];
            $this->pay("/api/borrow-requests/{$id}", $card)->assertJsonPath('result', 'successful');
            $this->assertEquals($balance, $this->cardBalance($card));
        }

        $id = $this->borrow($book, 2)['id'];
        $this->pay("/api/borrow-requests/{$id}", $card)->assertJsonPath('result', 'insufficient_funds');
        $this->assertEquals('19.00', $this->cardBalance($card));
        $this->getJson("/api/borrow-requests/{$id}")->assertJsonPath('data.payment_status', 'unpaid');
        $this->assertSame(4, $book->fresh()->reserved_quantity);
    }

    public function test_wrong_card_details_are_rejected_without_charging(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $id = $this->borrow(Book::factory()->create(['price' => 20]), 1)['id'];
        $url = "/api/borrow-requests/{$id}";

        $this->pay($url, '4111111111111111')->assertOk()->assertJsonPath('result', 'invalid_card');
        $this->pay($url, '4242424242424242', '11/30')->assertJsonPath('result', 'invalid_card');
        $this->pay($url, '4242424242424242', '12/30', '999')->assertJsonPath('result', 'invalid_card');

        $this->assertEquals('100.00', $this->cardBalance('4242424242424242'));
    }

    public function test_unfinished_payment_can_be_continued(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $id = $this->borrow(Book::factory()->create(['price' => 20]), 1)['id'];
        $url = "/api/borrow-requests/{$id}/payments";

        $paymentId = $this->postJson($url)->assertCreated()->json('payment.id');
        $this->postJson($url)->assertOk()->assertJsonPath('payment.id', $paymentId);

        $this->postJson("{$url}/{$paymentId}/complete", [
            'card_holder' => 'Sara Ahmad',
            'card_number' => '4242424242424242',
            'expiry_date' => '12/30',
            'cvv' => '123',
        ])->assertOk()->assertJsonPath('result', 'successful');

        $this->postJson($url)->assertForbidden();
    }

    public function test_paid_books_are_reserved_and_the_request_cannot_be_cancelled(): void
    {
        $book = Book::factory()->create(['quantity' => 2, 'price' => 20]);
        $urls = [];

        foreach (User::factory()->count(2)->create() as $user) {
            Sanctum::actingAs($user);
            $urls[] = '/api/borrow-requests/'.$this->borrow($book, 2)['id'];
        }

        $this->pay($urls[1], '4242424242424242')->assertJsonPath('result', 'successful');
        $this->assertSame(2, $book->fresh()->reserved_quantity);
        $this->patchJson("{$urls[1]}/status", ['status' => 'cancelled'])->assertForbidden();

        Sanctum::actingAs(User::first());
        $this->pay($urls[0], '4242424242424242')->assertJsonPath('result', 'out_of_stock');
        $this->assertEquals('60.00', $this->cardBalance('4242424242424242'));
        $this->getJson($urls[0])->assertJsonPath('data.payment_status', 'unpaid');
    }

    public function test_user_cannot_complete_a_payment_of_another_user(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $id = $this->borrow(Book::factory()->create(), 1)['id'];
        $paymentId = $this->postJson("/api/borrow-requests/{$id}/payments")->json('payment.id');

        Sanctum::actingAs(User::factory()->create());
        $this->postJson("/api/borrow-requests/{$id}/payments/{$paymentId}/complete", [
            'card_holder' => 'Sara Ahmad',
            'card_number' => '4242424242424242',
            'expiry_date' => '12/30',
            'cvv' => '123',
        ])->assertForbidden();
    }

    public function test_owner_can_return_books_in_parts(): void
    {
        $borrower = User::factory()->create();
        $book = Book::factory()->create(['quantity' => 5]);

        Sanctum::actingAs($borrower);
        $data = $this->borrow($book, 3);
        $url = "/api/borrow-requests/{$data['id']}/items/{$data['items'][0]['id']}/return";

        BorrowRequest::find($data['id'])->update(['status' => 'received', 'payment_status' => 'paid']);
        $book->update(['quantity' => 2]);

        $this->patchJson($url, ['quantity' => 1])->assertForbidden();

        Sanctum::actingAs(User::factory()->owner()->create());
        $this->patchJson($url, ['quantity' => 2])
            ->assertOk()
            ->assertJsonPath('data.returned_quantity', 2)
            ->assertJsonPath('data.remaining_quantity', 1);
        $this->assertSame(4, $book->fresh()->quantity);

        $this->patchJson($url, ['quantity' => 2])->assertJsonValidationErrors('quantity');

        $this->patchJson($url, ['quantity' => 1])->assertOk();
        $this->assertSame(5, $book->fresh()->quantity);
    }
}
