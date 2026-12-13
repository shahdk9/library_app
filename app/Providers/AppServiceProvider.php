<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use App\Models\BorrowRequest;
use App\Policies\BorrowRequestPolicy;
use Illuminate\Support\Facades\Gate;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        Gate::policy(BorrowRequest::class, BorrowRequestPolicy::class);
    }
}
