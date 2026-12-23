<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

#[Fillable([
    'tenant_id',
    'nama',
    'deskripsi',
    'kategori',
    'image_url',
    'harga',
    'harga_diskon',
    'stok',
    'pickup_deadline',
    'status',
])]
class Food extends Model
{
    use HasFactory, SoftDeletes;

    protected $table = 'foods';

    public const CATEGORIES = ['Makanan', 'Minuman', 'Roti/Kue'];

    public const STATUS_TERSEDIA = 'tersedia';

    public const STATUS_HABIS = 'habis';

    public const STATUS_NONAKTIF = 'nonaktif';

    protected function casts(): array
    {
        return [
            'harga' => 'integer',
            'harga_diskon' => 'integer',
            'stok' => 'integer',
            'pickup_deadline' => 'datetime',
        ];
    }

    public function tenant(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_id');
    }

    public function orderItems(): HasMany
    {
        return $this->hasMany(OrderItem::class, 'food_id');
    }

    public function getDiskonPersenAttribute(): int
    {
        if ($this->harga <= 0 || $this->harga_diskon >= $this->harga) {
            return 0;
        }

        return (int) round((($this->harga - $this->harga_diskon) / $this->harga) * 100);
    }
}
