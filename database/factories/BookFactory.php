<?php

namespace Database\Factories;

use App\Models\Book;
use App\Models\Category;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Book>
 */
class BookFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'category_id' => Category::factory(),
            'name' => fake()->sentence(3),
            'author' => fake()->name(),
            'pages' => fake()->numberBetween(80, 600),
            'quantity' => 5,
            'price' => 10,
            'description_ar' => 'وصف تجريبي للكتاب.',
            'description_en' => fake()->sentence(),
        ];
    }
}
