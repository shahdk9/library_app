<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('borrow_requests', function (Blueprint $table) {
            $table->string('payment_method')->nullable()->change();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        DB::table('borrow_requests')
            ->whereNull('payment_method')
            ->update(['payment_method' => 'card']);

        Schema::table('borrow_requests', function (Blueprint $table) {
            $table->string('payment_method')->nullable(false)->change();
        });
    }
};
