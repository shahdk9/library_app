# الباك إند (Laravel)

كود الباك إند لتطبيق استعارة الكتب، منفصل عن كود Flutter الموجود على `feature/auth-books` و`feature/admin-dashboard`.

## التشغيل أول مرة

المطلوب: PHP 8.4 أو أحدث، Composer، وMySQL (من XAMPP مثلاً).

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

لإرسال كود الاستعادة عن جد، حط بملف `.env` مفتاح textbee (`TEXTBEE_API_KEY`) أو توكن بوت تلغرام (`TELEGRAM_BOT_TOKEN`) أو التنين. إذا كانوا فاضيين، الكود بينكتب بملف `storage/logs/laravel.log`.

البوت بده أمر يضل شغال بتيرمنال تاني جنب `php artisan serve`، وعلى جهاز واحد بس بنفس الوقت:

```bash
php artisan telegram:listen
```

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

## الروابط (43)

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
| GET | `/books/recent` | آخر 10 كتب انضافت |
| GET | `/books/{id}` | |

- الموبايل بشكل `09xxxxxxxx`، وكلمة السر 8 محارف على الأقل.
- `search` بيدوّر باسم الكتاب والمؤلف وباسم التصنيف بالعربي والإنكليزي.
- كل كتاب بيرجع معه `quantity` (كل النسخ) و`available_quantity` (بدون المحجوز). اعرضوا للمستعير `available_quantity`.
- الكود 6 أرقام وصالح 5 دقايق، وبينبعت SMS وتلغرام سوا. إذا وصل من واحد منهن بيكفي، وإذا فشلوا التنين بيرجع 503.
- ليوصل الكود عالتلغرام، المستخدم لازم يفتح البوت مرة وحدة ويكبس "مشاركة رقمي" بعد ما يعمل حساب بالتطبيق، بنفس الرقم. بالتطبيق بيكفي زر بيفتح الرابط `https://t.me/Kitabi_lib_bot`.
- بعد تغيير كلمة السر المستخدم بيسجل دخول من جديد.

### للمسجل دخول

| الطلب | الرابط | البيانات |
|---|---|---|
| GET | `/me` | |
| POST | `/logout` | |
| GET | `/cart` | كتب السلة، ومعها `total_amount` |
| POST | `/cart` | `book_id`, `quantity`. إذا الكتاب موجود بتزيد الكمية |
| PATCH | `/cart/{id}` | `quantity`، و`id` هو رقم العنصر بالسلة مو رقم الكتاب |
| DELETE | `/cart/{id}` | حذف عنصر من السلة |
| DELETE | `/cart` | تفضية السلة |
| POST | `/cart/checkout` | `location`, `books`. بيحوّل السلة لطلب وبيفضّيها |
| GET | `/borrow-requests` | المستعير بيشوف طلباته، وصاحب المكتبة بيشوف الكل |
| POST | `/borrow-requests` | `location`, `books` |
| GET | `/borrow-requests/{id}` | |
| PATCH | `/borrow-requests/{id}/status` | `status`: `sent` (صاحب المكتبة، والطلب مدفوع) أو `cancelled` |
| PATCH | `/borrow-requests/{id}/receive` | المستعير بيأكد الاستلام |
| POST | `/borrow-requests/{id}/payments` | بدء الدفع، وبيرجع `payment.id` |
| POST | `/borrow-requests/{id}/payments/{paymentId}/complete` | `card_holder`, `card_number`, `expiry_date`, `cvv` |
| GET | `/favorites` | كتب المفضلة، الأحدث أول |
| POST | `/favorites/{id}` | إضافة كتاب للمفضلة، و`id` هو رقم الكتاب |
| DELETE | `/favorites/{id}` | حذف كتاب من المفضلة |
| POST | `/borrow-requests/{id}/pay-with-points` | دفع الطلب كامل بالنقاط |
| GET | `/points` | سجل النقاط، ومعه `points_balance` |
| GET | `/notifications` | الإشعارات، الأحدث أول، ومعها `unread_count`. اختياري: `per_page`, `page` |
| PATCH | `/notifications/{id}/read` | تعليم إشعار كمقروء |
| PATCH | `/notifications/read-all` | تعليم كل الإشعارات كمقروءة |

مثال طلب استعارة:

```json
{
  "location": "Damascus, Mazzeh",
  "books": [
    { "id": 1, "quantity": 1, "due_date": "2027-01-20" }
  ]
}
```

- `status`: `preparing` أو `sent` أو `received` أو `cancelled`.
- `due_date` بينبعت وبيرجع بشكل `2027-01-20`.
- `payment_status`: `unpaid` أو `paid`.
- `payment_method`: `null` قبل الدفع، وبعده `card` أو `points`. الباك بيحطها لحاله.
- كمية الكتاب بتنحجز لما يندفع الطلب، وبتنقص من المخزون لما يصير `sent`. الطلب المدفوع ما بينلغى.
- لصاحب المكتبة، كل طلب بيرجع معه `user` (`id`, `name`, `mobile`) بجلب الطلبات وبتغيير الحالة. المستعير ما بترجعله.
- الطلب بينعمل بطريقة وحدة من تنتين: `POST /borrow-requests` إذا السلة محفوظة بالتطبيق، أو `POST /cart/checkout` إذا السلة محفوظة بالباك. نفس البيانات ونفس الرد، بس بـ `checkout` لازم `books` تطابق السلة، وإلا بيرجع 422.
- `/favorites` بيرجع الكتب بنفس شكل `/books`، بس بدون صفحات.
- إذا الكتاب موجود بالمفضلة وانضاف مرة تانية ما بيتكرر.

### الدفع

الدفع تجريبي، وبيصير بخطوتين: بدء الدفع بيرجع `payment.id`، وبعدها منبعت بيانات البطاقة على رابط `complete`:

```json
{
  "card_holder": "Sara Ahmad",
  "card_number": "4242424242424242",
  "expiry_date": "12/30",
  "cvv": "123"
}
```

بطاقات التجربة، وكلها `expiry_date` تبعها `12/30` و`cvv` تبعها `123`:

| رقم البطاقة | الرصيد | `result` |
|---|---|---|
| `4242424242424242` | 100 | `successful`، وبينخصم المبلغ. لما يخلص الرصيد بترجع `insufficient_funds` |
| `4000000000009995` | 5 | `insufficient_funds` إذا الطلب أغلى من رصيدها |
| `4000000000000002` | موقوفة | `declined` |

- الرد دايماً 200 إذا البيانات شكلها صحيح، فاعتمدوا على `result` مو على كود الرد. بطاقة منتهية بترجع `expired_card`، وإذا خلصت الكمية قبل الدفع بترجع `out_of_stock`.
- رقم بطاقة مو موجود، أو `cvv` أو تاريخ غلط، بيرجع `invalid_card`.
- لإضافة البطاقات أو إرجاع رصيدها متل الأول: `php artisan db:seed --class=TestCardSeeder`
- إذا فشل الدفع، ابدؤوا دفعة جديدة وجربوا مرة تانية.
- إذا المستخدم بلّش الدفع وما كمّل، ابعتوا بدء الدفع مرة تانية وبيرجع نفس `payment.id` ليكمّل فيه.

### الإشعارات

| `type` | لمين وإيمتى | `data` |
|---|---|---|
| `new_order` | لصاحب المكتبة، لما يجي طلب جديد | `borrow_request_id`, `borrower_name` |
| `order_sent` | للمستعير، لما ينبعت طلبه | `borrow_request_id` |
| `return_reminder` | للمستعير، لما يضل يومين أو أقل لموعد الإرجاع | `borrow_request_id`, `book_id`, `book_name`, `due_date`, `days_left` |

- الباك بيبعت النوع والبيانات، والتطبيق بيكتب الجملة حسب لغته.
- `id` الإشعار نص مو رقم. و`read_at` بيكون `null` إذا لسا ما انقرا.
- التذكير بينبعت مرة وحدة لكل كتاب، كل يوم الساعة 9 الصبح. لازم يكون `php artisan schedule:work` شغال بتيرمنال تاني، أو بيتشغل باليد: `php artisan reminders:send`.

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
| PATCH | `/borrow-requests/{id}/items/{itemId}/return` | `quantity`: الكمية المرجّعة |
| GET | `/users` | المستخدمين. اختياري: `search`, `role`, `per_page`, `page` |
| GET | `/reports/borrowed-books` | `from`, `to` |
| GET | `/reports/borrow-requests` | `from`, `to` |

- إذا في صورة، الطلب بينبعت `multipart/form-data` مو JSON. ولتعديل كتاب مع صورة ابعتوا `POST` على `/books/{id}` ومعه خانة `_method=PATCH`.
- اسم التصنيف ووصف الكتاب بلغتين. الوصف ممكن يرجع `null` بلغة منهن، فاعرضوا التانية.
- الإرجاع بيصير بعد ما يصير الطلب `received`، وممكن على دفعات. `itemId` هو رقم العنصر جوا `items` مو رقم الكتاب، ومعه بيرجع `returned_quantity` و`remaining_quantity`. الكمية بترجع للمخزون لحالها.
- السعر أقل شي `0.01`، وكمية الكتاب ما بتنزل تحت المحجوز، وإلا بيرجع 422.

### التقارير

`from` و`to` إجباريين بشكل `2026-12-01`، والفترة بتشمل اليومين، وبتنحسب حسب تاريخ إنشاء الطلب. مثال: `/reports/borrowed-books?from=2026-12-01&to=2026-12-31`

الكتب المستعارة، الأكتر استعارة أول. بينحسب بس الطلب يلي حالته `sent` أو `received`:

```json
{
  "message": "Borrowed books report retrieved successfully.",
  "data": {
    "from": "2026-12-01",
    "to": "2026-12-31",
    "total_borrowed": 5,
    "books": [
      { "id": 1, "name": "Atomic Habits", "author": "James Clear", "borrowed_quantity": 3 },
      { "id": 4, "name": "Clean Code", "author": "Robert Martin", "borrowed_quantity": 2 }
    ]
  }
}
```

الطلبات. المبلغ بيحسب الطلبات المدفوعة يلي ما انلغت:

```json
{
  "message": "Borrow requests report retrieved successfully.",
  "data": {
    "from": "2026-12-01",
    "to": "2026-12-31",
    "total_requests": 5,
    "by_status": { "preparing": 1, "sent": 2, "received": 1, "cancelled": 1 },
    "paid_requests": 3,
    "paid_amount": 27.5
  }
}
```

## التيستات

```bash
php artisan test
```

## طريقة الشغل

- كل ميزة بفرع لحالها، مثلاً `feature/backend-auth` أو `feature/backend-orders`، وبعد التجربة بتندمج على `backend`.
- ممنوع رفع `.env` ومجلد `vendor`.
- أي تغيير بشكل الـ API بيتخبّر فيه الفرونت قبل ما يندمج.
