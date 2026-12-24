# الباك إند (Laravel)

كود الباك إند لتطبيق استعارة الكتب، منفصل عن كود Flutter الموجود على `feature/auth-books` و`feature/admin-dashboard`.

## التشغيل أول مرة

المطلوب: PHP 8.3 أو أحدث، Composer، وMySQL (من XAMPP مثلاً).

```bash
git clone -b feature/backend-auth https://github.com/shahdk9/library_app.git library_backend
cd library_backend
composer install
```

انسخ ملف `.env.example` وسمّي النسخة `.env`، وعدّل فيه قاعدة البيانات:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=library_management
DB_USERNAME=root
DB_PASSWORD=
```

اعمل قاعدة بيانات فاضية باسم `library_management` من phpMyAdmin، وبعدها:

```bash
php artisan key:generate
php artisan migrate --seed
php artisan storage:link
php artisan serve
```

الرابط الأساسي: `http://localhost:8000/api`. من محاكي أندرويد: `http://10.0.2.2:8000/api`.

إذا المشروع شغال عندك من قبل وسحبت تحديث جديد: `composer install` وبعدها `php artisan migrate`.

## حسابات للتجربة

كلمة السر لكل الحسابات: `password`

| الموبايل | النوع |
|---|---|
| `0900000000` | صاحب المكتبة (`owner`) |
| `0911111111` | مستعير (`borrower`) |
| `0922222222` | مستعير (`borrower`) |

## قواعد عامة

- ابعتوا مع كل طلب: `Accept: application/json`.
- الطلبات المحمية بدها كمان: `Authorization: Bearer {token}`. التوكن بيرجع من `register` و`login`.
- البيانات بترجع جوا `data`، والقوائم المقسمة لصفحات معها `links` و`meta`.

| الكود | المعنى |
|---|---|
| 200 / 201 | نجح / انضاف |
| 401 | التوكن ناقص أو غلط، أو بيانات الدخول غلط |
| 403 | مسجل دخول بس ما مسموحله |
| 404 | غير موجود |
| 409 | ما بينحذف لأنه مربوط ببيانات تانية |
| 422 | بيانات غلط، والتفاصيل جوا `errors` |
| 429 | محاولات كتير، جرب بعد دقيقة |

## الروابط (23)

### للكل

| الطلب | الرابط | البيانات |
|---|---|---|
| POST | `/register` | `name`, `mobile`, `password`, `password_confirmation` |
| POST | `/login` | `mobile`, `password` |
| POST | `/forgot-password` | `mobile` |
| POST | `/reset-password` | `mobile`, `code`, `password`, `password_confirmation` |
| GET | `/categories` | |
| GET | `/categories/{id}` | |
| GET | `/books` | اختياري: `search`, `category_id`, `per_page`, `page` |
| GET | `/books/{id}` | |

- الموبايل بشكل `09xxxxxxxx`، وكلمة السر 8 محارف على الأقل.
- `search` بيدوّر باسم الكتاب وباسم التصنيف بالعربي والإنكليزي.
- الكود 6 أرقام وصالح 5 دقايق. بعد تغيير كلمة السر المستخدم بيسجل دخول من جديد.

### للمسجل دخول

| الطلب | الرابط | البيانات |
|---|---|---|
| GET | `/me` | |
| POST | `/logout` | |
| GET | `/borrow-requests` | المستعير بيشوف طلباته، وصاحب المكتبة بيشوف الكل |
| POST | `/borrow-requests` | `location`, `payment_method`, `books` |
| GET | `/borrow-requests/{id}` | |
| PATCH | `/borrow-requests/{id}/status` | `status`: `sent` (صاحب المكتبة، والطلب مدفوع) أو `cancelled` |
| PATCH | `/borrow-requests/{id}/receive` | المستعير بيأكد الاستلام |
| POST | `/borrow-requests/{id}/payments` | بدء الدفع |

مثال طلب استعارة:

```json
{
  "location": "Damascus, Mazzeh",
  "payment_method": "cash",
  "books": [
    { "id": 1, "quantity": 1, "due_date": "2027-01-20" }
  ]
}
```

- `status`: `preparing` أو `sent` أو `received` أو `cancelled`.
- `payment_status`: `unpaid` أو `paid`.
- كمية الكتاب بتنقص لما يصير الطلب `sent`.

### لصاحب المكتبة بس

| الطلب | الرابط | البيانات |
|---|---|---|
| POST | `/categories` | `name_ar`, `name_en` |
| PATCH | `/categories/{id}` | `name_ar` أو `name_en` أو الاثنين |
| DELETE | `/categories/{id}` | |
| POST | `/books` | `name`, `author`, `category_id`, `quantity`, `price`، واختياري: `description_ar`, `description_en`, `pages`, `image` |
| PATCH | `/books/{id}` | أي خانة من خانات الكتاب |
| PATCH | `/books/move` | `books`: قائمة من `id` و`category_id` |
| DELETE | `/books` | `id` لكتاب واحد، أو `ids` لأكتر من كتاب |

- إذا في صورة، الطلب بينبعت `multipart/form-data` مو JSON. ولتعديل كتاب مع صورة ابعتوا `POST` على `/books/{id}` ومعه خانة `_method=PATCH`.
- اسم التصنيف ووصف الكتاب بلغتين. الوصف ممكن يرجع `null` بلغة منهن، فاعرضوا التانية.

## التيستات

```bash
php artisan test
```

## طريقة الشغل

- كل ميزة بفرع لحالها، مثلاً `feature/backend-auth` أو `feature/backend-orders`، وبعد التجربة بتندمج على `backend`.
- ممنوع رفع `.env` ومجلد `vendor`.
- أي تغيير بشكل الـ API بيتخبّر فيه الفرونت قبل ما يندمج.
