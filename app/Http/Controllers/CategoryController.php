<?php

namespace App\Http\Controllers;

use App\Http\Requests\storeCategoryRequest;
use App\Http\Requests\UpdateCategoryRequest;
use App\Http\Resources\CategoryResource;
use App\Models\Category;
use Illuminate\Http\Request;

class CategoryController extends Controller
{
    public function index()
    {
        $categories = Category::all();

        return CategoryResource::collection($categories);
    }

    public function store(storeCategoryRequest $request)
    {
        $validated = $request->validated();

        $category = Category::create($validated);

        return (new CategoryResource($category))
               ->additional([
                'message'=> 'Category created successfully.'
               ])
               ->response()
               ->setStatusCode(201);
    }

    public function show(Category $category)
    {
        return new CategoryResource($category);
    }

    public function update(UpdateCategoryRequest $request, Category $category)
    {
        $validated = $request->validated();

        $category->update($validated);

        return (new CategoryResource($category))
        ->additional([
            'message' => 'Category updated successfully.'
        ]);
    }

    public function destroy(Category $category)
    {
        if ($category->books()->exists()) {
            return response()->json([
                'status'  =>false,
                'message' => 'A category containing books cannot be deleted. Please move the books first.',
            ], 409);
        }
        //لا داعي لريسورسز لأنه الدالة بس عم تحذف ما بترجع بيانات 
        $category->delete();

        return response()->json([
            'status'  =>true,
            'message' => 'The category has been deleted successfully.',
        ], 200);
    }
}
