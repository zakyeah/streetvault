<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Category;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class CategoryController extends Controller
{
    public function index()
    {
        $categories = Category::orderBy('name')->get();

        return response()->json([
            'success' => true,
            'message' => 'Categories retrieved',
            'data'    => $categories,
            'errors'  => null,
        ], 200);
    }

    public function store(Request $request)
    {
        $request->validate([
            'name'      => 'required|string|max:100',
            'slug'      => 'nullable|string|max:120|unique:categories,slug',
            'image'     => 'nullable|string|max:255',
            'is_active' => 'sometimes|boolean',
        ]);

        $slug = $request->slug ?: Str::slug($request->name);

        $category = Category::create([
            'name'      => $request->name,
            'slug'      => $slug,
            'image'     => $request->image,
            'is_active' => $request->boolean('is_active', true),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Category created',
            'data'    => $category,
            'errors'  => null,
        ], 201);
    }

    public function show($id)
    {
        $category = Category::find($id);
        if (!$category) {
            return response()->json([
                'success' => false, 'message' => 'Category not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        return response()->json([
            'success' => true, 'message' => 'Category retrieved',
            'data' => $category, 'errors' => null,
        ], 200);
    }

    public function update(Request $request, $id)
    {
        $category = Category::find($id);
        if (!$category) {
            return response()->json([
                'success' => false, 'message' => 'Category not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        $request->validate([
            'name'      => 'sometimes|required|string|max:100',
            'slug'      => 'nullable|string|max:120|unique:categories,slug,' . $id,
            'image'     => 'nullable|string|max:255',
            'is_active' => 'sometimes|boolean',
        ]);

        $category->update($request->only('name', 'slug', 'image', 'is_active'));

        return response()->json([
            'success' => true, 'message' => 'Category updated',
            'data' => $category->fresh(), 'errors' => null,
        ], 200);
    }

    public function destroy($id)
    {
        $category = Category::find($id);
        if (!$category) {
            return response()->json([
                'success' => false, 'message' => 'Category not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        // Cegah hapus jika masih ada produk
        if ($category->products()->count() > 0) {
            return response()->json([
                'success' => false,
                'message' => 'Cannot delete category with existing products',
                'data'    => null, 'errors' => null,
            ], 422);
        }

        $category->delete();

        return response()->json([
            'success' => true, 'message' => 'Category deleted',
            'data' => null, 'errors' => null,
        ], 200);
    }
}