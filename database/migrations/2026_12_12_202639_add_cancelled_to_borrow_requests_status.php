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
        Schema::table('borrow_requests', function (Blueprint $table) {
            $table->enum('status', [
                'preparing',
                'sent',
                'received',
                'cancelled',
            ])->default('preparing')->change();
        });
    }

    public function down(): void
    {
        Schema::table('borrow_requests', function (Blueprint $table) {
            $table->enum('status', [
                'preparing',
                'sent',
                'received',
            ])->default('preparing')->change();
        });
    }
};
