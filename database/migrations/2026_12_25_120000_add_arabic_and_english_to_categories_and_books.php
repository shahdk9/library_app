<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('categories', function (Blueprint $table) {
            $table->renameColumn('name', 'name_en');
        });

        Schema::table('categories', function (Blueprint $table) {
            $table->string('name_ar')->nullable()->after('id');
        });

        DB::table('categories')->update(['name_ar' => DB::raw('name_en')]);

        Schema::table('categories', function (Blueprint $table) {
            $table->string('name_ar')->nullable(false)->change();
            $table->unique('name_ar');
        });

        Schema::table('books', function (Blueprint $table) {
            $table->renameColumn('description', 'description_en');
        });

        Schema::table('books', function (Blueprint $table) {
            $table->text('description_ar')->nullable()->after('price');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('categories', function (Blueprint $table) {
            $table->dropUnique(['name_ar']);
        });

        Schema::table('categories', function (Blueprint $table) {
            $table->dropColumn('name_ar');
        });

        Schema::table('categories', function (Blueprint $table) {
            $table->renameColumn('name_en', 'name');
        });

        Schema::table('books', function (Blueprint $table) {
            $table->dropColumn('description_ar');
        });

        Schema::table('books', function (Blueprint $table) {
            $table->renameColumn('description_en', 'description');
        });
    }
};
