<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('point_transactions', function (Blueprint $table) {
            $table->id();

            $table->foreignId('user_id')
                ->constrained()
                ->restrictOnDelete();

            $table->foreignId('borrow_request_id')
                ->constrained()
                ->restrictOnDelete();

            $table->foreignId('borrow_request_item_id')
                ->nullable()
                ->constrained()
                ->restrictOnDelete();

            $table->enum('type', ['earn', 'redeem']);

            $table->decimal('points', 16, 4);//بتسمح ب16 رقم بالمجموع منها 4 بعد الفاصلة

            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('point_transactions');
    }
};
