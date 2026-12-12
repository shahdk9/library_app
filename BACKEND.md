# الباك إند (Laravel)

هاد الفرع `backend` مخصص لكود الباك إند تبع تطبيق المكتبة، ومنفصل تماماً عن كود Flutter يلي على `main` و`feature/auth-books`.

## كيف ترفع مشروع Laravel على هالفرع (أول مرة)

من جوا مجلد مشروع Laravel على جهازك:

```bash
git init
git remote add origin https://github.com/shahdk9/library_app.git
git fetch origin backend
git checkout -b backend origin/backend
git add .
git commit -m "Add Laravel backend project"
git push -u origin backend
```

قبل `git add .` تأكد إنه ملف `.gitignore` تبع Laravel موجود، مشان ما ينرفع `.env` (فيه مفاتيح سرية) ولا مجلد `vendor`.

## طريقة الشغل

- كل ميزة بفرع لحالها بيطلع من `backend`، مثلاً `backend/auth` أو `backend/orders`.
- لما تخلص الميزة وتتجرّب بـ Postman، بتندمج على `backend`.
- أي تغيير بشكل الـ API بيتخبّر فيه الفرونت قبل ما يندمج.
