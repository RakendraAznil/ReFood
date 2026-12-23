<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable([
    'consumer_id',
    'tenant_id',
    'ticket_code',
    'total_harga',
    'payment_status',
    'status_pesanan',
])]
class Order extends Model
{
    use HasFactory;

    public const STATUS_MENUNGGU = 'Menunggu';

    public const STATUS_DIPROSES = 'Diproses';

    public const STATUS_SELESAI = 'Selesai';

    public const STATUS_DIBATALKAN = 'Dibatalkan';

    public const PAYMENT_BELUM_BAYAR = 'belum_bayar';

    public const PAYMENT_LUNAS = 'lunas';

    protected function casts(): array
    {
        return [
            'total_harga' => 'integer',
        ];
    }

    public function consumer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'consumer_id');
    }

    public function tenant(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_id');
    }

    public function items(): HasMany
    {
        return $this->hasMany(OrderItem::class, 'order_id');
    }
}
