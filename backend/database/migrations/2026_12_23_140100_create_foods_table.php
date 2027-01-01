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
        Schema::create('foods', function (Blueprint $table) {
            $table->id();
            $table->foreignId('tenant_id')->constrained('tenant_profiles')->cascadeOnDelete();
            $table->string('nama');
            $table->text('deskripsi')->nullable();
            $table->enum('kategori', ['Makanan', 'Minuman', 'Roti/Kue']);
            $table->string('image_url')->nullable();
            $table->unsignedInteger('harga');
            $table->unsignedInteger('harga_diskon');
            $table->unsignedInteger('stok')->default(0);
            $table->dateTime('pickup_deadline');
            $table->enum('status', ['tersedia', 'habis', 'nonaktif'])->default('tersedia');
            $table->timestamps();
            $table->softDeletes();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('foods');
    }
};
