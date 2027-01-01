<?php

namespace Database\Seeders;

use App\Models\Book;
use App\Models\Category;
use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $this->call(TestCardSeeder::class);

        User::factory()->owner()->create(['name' => 'Library Owner', 'mobile' => '0900000000']);
        User::factory()->create(['name' => 'Sara Ahmad', 'mobile' => '0911111111']);
        User::factory()->create(['name' => 'Mohammad Ali', 'mobile' => '0922222222']);

        $books = [
            'تطوير الذات|Self Development' => [
                ['name' => 'Atomic Habits', 'author' => 'James Clear', 'quantity' => 5, 'price' => 12],
            ],
            'روايات|Novels' => [
                ['name' => 'The Midnight Library', 'author' => 'Matt Haig', 'quantity' => 3, 'price' => 10],
                ['name' => 'Zikola Land', 'author' => 'Amr Abdulhamid', 'quantity' => 4, 'price' => 8, 'description_en' => null],
            ],
            'برمجة|Programming' => [
                ['name' => 'Clean Code', 'author' => 'Robert Martin', 'quantity' => 2, 'price' => 20],
                ['name' => 'Grokking Algorithms', 'author' => 'Aditya Bhargava', 'quantity' => 6, 'price' => 18],
            ],
            'علوم|Science' => [
                ['name' => 'A Brief History of Time', 'author' => 'Stephen Hawking', 'quantity' => 0, 'price' => 15],
            ],
        ];

        foreach ($books as $categoryNames => $categoryBooks) {
            [$nameAr, $nameEn] = explode('|', $categoryNames);

            $category = Category::create(['name_ar' => $nameAr, 'name_en' => $nameEn]);

            foreach ($categoryBooks as $book) {
                Book::factory()->for($category)->create($book);
            }
        }
    }
}
