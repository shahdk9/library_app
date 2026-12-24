<?php

namespace Database\Factories;

use App\Models\Category;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Category>
 */
class CategoryFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'name_ar' => 'تصنيف '.fake()->unique()->numberBetween(1, 100000),
            'name_en' => 'Category '.fake()->unique()->numberBetween(1, 100000),
        ];
    }
}
