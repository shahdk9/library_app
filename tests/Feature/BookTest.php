<?php

namespace Tests\Feature;

use App\Models\Book;
use App\Models\Category;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class BookTest extends TestCase
{
    use RefreshDatabase;

    public function test_books_can_be_listed_by_category_and_name(): void
    {
        $novels = Category::factory()->create();
        Book::factory()->for($novels)->create(['name' => 'Zikola Land', 'quantity' => 4]);
        Book::factory()->create(['name' => 'Clean Code']);

        $this->getJson('/api/books')->assertOk()->assertJsonCount(2, 'data');
        $this->getJson("/api/books?category_id={$novels->id}")
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.quantity', 4);
        $this->getJson('/api/books?search=clean')->assertJsonCount(1, 'data');
        $this->getJson('/api/books?search=')->assertOk()->assertJsonCount(2, 'data');
    }

    public function test_owner_can_add_a_book(): void
    {
        Storage::fake('public');
        Sanctum::actingAs(User::factory()->owner()->create());

        $book = [
            'name' => 'Dune',
            'author' => 'Frank Herbert',
            'category_id' => Category::factory()->create()->id,
            'quantity' => 3,
            'price' => 9.5,
            'description_en' => 'A desert planet.',
        ];

        $this->postJson('/api/books', $book)
            ->assertCreated()
            ->assertJsonPath('data.description_en', 'A desert planet.')
            ->assertJsonPath('data.description_ar', null)
            ->assertJsonPath('data.image', null);

        $image = UploadedFile::fake()->createWithContent('dune.png', base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=='));
        $this->post('/api/books', [...$book, 'image' => $image, 'pages' => 600], ['Accept' => 'application/json'])
            ->assertCreated()
            ->assertJsonPath('data.pages', 600);

        Storage::disk('public')->assertExists(Book::latest('id')->first()->image);
    }

    public function test_books_can_be_searched_by_author(): void
    {
        Book::factory()->create(['name' => 'Clean Code', 'author' => 'Robert Martin']);
        Book::factory()->create(['name' => 'Dune', 'author' => 'Frank Herbert']);

        $this->getJson('/api/books?search=martin')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Clean Code');
    }

    public function test_book_numbers_must_be_reasonable(): void
    {
        Sanctum::actingAs(User::factory()->owner()->create());
        $book = Book::factory()->create();
        $tooBig = ['price' => 99999999999, 'quantity' => 99999999999, 'pages' => 99999999999];

        $this->postJson('/api/books', $tooBig)->assertJsonValidationErrors(['price', 'quantity', 'pages']);
        $this->patchJson("/api/books/{$book->id}", $tooBig)->assertJsonValidationErrors(['price', 'quantity', 'pages']);

        $this->postJson('/api/books', ['price' => 0])->assertJsonValidationErrors('price');
        $this->patchJson("/api/books/{$book->id}", ['price' => 0])->assertJsonValidationErrors('price');
    }

    public function test_quantity_cannot_go_below_the_reserved_copies(): void
    {
        Sanctum::actingAs(User::factory()->owner()->create());
        $book = Book::factory()->create(['quantity' => 5]);
        $book->increment('reserved_quantity', 2);

        $this->getJson("/api/books/{$book->id}")
            ->assertJsonPath('data.quantity', 5)
            ->assertJsonPath('data.available_quantity', 3);

        $this->patchJson("/api/books/{$book->id}", ['quantity' => 1])->assertJsonValidationErrors('quantity');
        $this->patchJson("/api/books/{$book->id}", ['quantity' => 2])
            ->assertOk()
            ->assertJsonPath('data.available_quantity', 0);
    }

    public function test_only_the_owner_can_manage_books_and_categories(): void
    {
        $book = Book::factory()->create(['price' => 10]);

        $this->patchJson("/api/books/{$book->id}", ['price' => 1])->assertUnauthorized();

        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/categories', ['name_ar' => 'روايات', 'name_en' => 'Novels'])->assertForbidden();
        $this->postJson('/api/books', [])->assertForbidden();
        $this->patchJson("/api/books/{$book->id}", ['price' => 1])->assertForbidden();
        $this->deleteJson('/api/books', ['id' => $book->id])->assertForbidden();

        $this->assertEquals(10, $book->fresh()->price);
    }

    public function test_books_can_be_searched_by_category_name_in_both_languages(): void
    {
        $novels = Category::factory()->create(['name_ar' => 'روايات', 'name_en' => 'Novels']);
        $science = Category::factory()->create(['name_ar' => 'علوم', 'name_en' => 'Science']);
        Book::factory()->for($novels)->create(['name' => 'أرض زيكولا']);
        Book::factory()->for($science)->create(['name' => 'Cosmos']);

        foreach (['روايات', 'novel', 'زيكولا'] as $search) {
            $this->getJson('/api/books?search='.urlencode($search))
                ->assertOk()
                ->assertJsonCount(1, 'data')
                ->assertJsonPath('data.0.name', 'أرض زيكولا')
                ->assertJsonPath('data.0.category.name_ar', 'روايات')
                ->assertJsonPath('data.0.category.name_en', 'Novels');
        }

        $this->getJson("/api/books?search=novel&category_id={$science->id}")->assertJsonCount(0, 'data');
    }

    public function test_owner_can_edit_one_description_only(): void
    {
        Sanctum::actingAs(User::factory()->owner()->create());
        $book = Book::factory()->create(['description_ar' => null, 'description_en' => 'A novel.']);

        $this->patchJson("/api/books/{$book->id}", ['description_ar' => 'رواية.'])
            ->assertOk()
            ->assertJsonPath('data.description_ar', 'رواية.')
            ->assertJsonPath('data.description_en', 'A novel.');
    }

    public function test_category_needs_both_names_and_they_must_be_unique(): void
    {
        Sanctum::actingAs(User::factory()->owner()->create());

        $this->postJson('/api/categories', ['name_ar' => 'روايات', 'name_en' => 'Novels'])
            ->assertCreated()
            ->assertJsonPath('data.name_ar', 'روايات')
            ->assertJsonPath('data.name_en', 'Novels');

        $this->postJson('/api/categories', ['name_ar' => 'علوم'])->assertJsonValidationErrors('name_en');
        $this->postJson('/api/categories', ['name_en' => 'Science'])->assertJsonValidationErrors('name_ar');
        $this->postJson('/api/categories', ['name_ar' => 'روايات', 'name_en' => 'Stories'])->assertJsonValidationErrors('name_ar');
        $this->postJson('/api/categories', ['name_ar' => 'قصص', 'name_en' => 'Novels'])->assertJsonValidationErrors('name_en');
    }

    public function test_owner_can_edit_one_category_name_only(): void
    {
        Sanctum::actingAs(User::factory()->owner()->create());
        $category = Category::factory()->create(['name_ar' => 'رواية', 'name_en' => 'Novels']);

        $this->patchJson("/api/categories/{$category->id}", ['name_ar' => 'روايات', 'name_en' => 'Novels'])->assertOk();
        $this->patchJson("/api/categories/{$category->id}", ['name_ar' => 'روايات عربية'])
            ->assertOk()
            ->assertJsonPath('data.name_ar', 'روايات عربية')
            ->assertJsonPath('data.name_en', 'Novels');
        $this->patchJson("/api/categories/{$category->id}", ['name_en' => ''])->assertJsonValidationErrors('name_en');
    }

    public function test_category_with_books_cannot_be_deleted(): void
    {
        Sanctum::actingAs(User::factory()->owner()->create());
        $book = Book::factory()->create();

        $this->deleteJson("/api/categories/{$book->category_id}")->assertConflict();
    }

    public function test_owner_can_move_books_to_another_category(): void
    {
        Sanctum::actingAs(User::factory()->owner()->create());
        $book = Book::factory()->create();
        $category = Category::factory()->create();

        $this->patchJson('/api/books/move', ['books' => [['id' => $book->id, 'category_id' => $category->id]]])->assertOk();

        $this->assertSame($category->id, $book->fresh()->category_id);
    }
}
