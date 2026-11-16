const port = process.env.PORT || 3000;

async function getLessons() {
  try {
    const file = Bun.file('./assets/data/lessons.json');
    if (await file.exists()) {
      return JSON.parse(await file.text());
    }
  } catch (e) {
    console.error('Error reading lessons.json:', e);
  }
  return [];
}

const server = Bun.serve({
  port,
  async fetch(req) {
    const url = new URL(req.url);

    if (url.pathname === '/api/lessons') {
      const lessons = await getLessons();
      return new Response(JSON.stringify(lessons, null, 2), {
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const lessons = await getLessons();
    const lessonsListHtml = lessons.map(l => `
      <div style="background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 8px; padding: 12px; margin-bottom: 8px;">
        <div style="display: flex; justify-content: space-between; align-items: center;">
          <strong style="color: #38bdf8;">${l.title}</strong>
          <span style="font-size: 12px; color: #94a3b8; background: #334155; padding: 2px 8px; border-radius: 12px;">${l.subject}</span>
        </div>
        <div style="font-size: 13px; color: #cbd5e1; margin-top: 4px;">
          صفحه: ${l.page_number} ${l.end_page ? `تا ${l.end_page}` : ''} | مسیر: <code>${l.book_path}</code>
        </div>
      </div>
    `).join('');

    const html = `<!DOCTYPE html>
<html lang="fa" dir="rtl">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Offline PDF Reader - AI Studio Workspace</title>
  <style>
    body {
      font-family: system-ui, -apple-system, sans-serif;
      background: #0f172a;
      color: #f8fafc;
      margin: 0;
      padding: 24px;
      display: flex;
      justify-content: center;
    }
    .container {
      max-width: 720px;
      width: 100%;
    }
    .header {
      background: linear-gradient(135deg, #1e293b, #0f172a);
      border: 1px solid #334155;
      border-radius: 16px;
      padding: 24px;
      margin-bottom: 20px;
      box-shadow: 0 4px 20px rgba(0,0,0,0.3);
    }
    .badge {
      display: inline-block;
      background: #0284c7;
      color: #fff;
      font-size: 12px;
      font-weight: 600;
      padding: 4px 10px;
      border-radius: 20px;
      margin-bottom: 12px;
    }
    h1 {
      margin: 0 0 8px 0;
      font-size: 22px;
      color: #f1f5f9;
    }
    p {
      margin: 0 0 12px 0;
      color: #94a3b8;
      font-size: 14px;
      line-height: 1.6;
    }
    .section {
      background: #1e293b;
      border: 1px solid #334155;
      border-radius: 12px;
      padding: 20px;
      margin-bottom: 16px;
    }
    h2 {
      font-size: 16px;
      color: #38bdf8;
      margin-top: 0;
      margin-bottom: 14px;
    }
    code {
      font-family: monospace;
      color: #f43f5e;
      background: rgba(244, 63, 94, 0.1);
      padding: 2px 6px;
      border-radius: 4px;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <div class="badge">Google AI Studio Connected</div>
      <h1>اپلیکیشن کتاب‌خوان آفلاین (Offline PDF Reader)</h1>
      <p>این پروژه یک اپلیکیشن کراس‌پلتفرم فلاتر (Android APK + Windows EXE) است. محیط AI Studio هم‌اکنون با موفقیت به پروژه متصل شده و اجرا می‌شود.</p>
    </div>

    <div class="section">
      <h2>فهرست درس‌ها (از assets/data/lessons.json)</h2>
      <div>${lessonsListHtml || '<p>درسی یافت نشد.</p>'}</div>
    </div>

    <div class="section">
      <h2>دستورات اجرای فلاتر</h2>
      <p>برای اجرای کلاینت اصلی فلاتر روی سیستم یا شبیه‌ساز:</p>
      <p><code>flutter run -d chrome</code> یا <code>flutter run -d windows</code></p>
    </div>
  </div>
</body>
</html>`;

    return new Response(html, {
      headers: { 'Content-Type': 'text/html; charset=utf-8' },
    });
  },
});

console.log(`AI Studio Bun server running on port ${server.port}`);
