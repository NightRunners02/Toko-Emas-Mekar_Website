import express from 'express';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = Number(process.env.PORT) || 3000;

app.use(express.static(__dirname, {
  setHeaders: (res) => {
    res.set('Access-Control-Allow-Origin', '*');
  }
}));

const adminSections = [
  'login',
  'dashboard',
  'perhiasan',
  'pesanan',
  'layanan',
  'blog',
  'testimoni-faq',
  'tim-partner',
  'newsletter',
  'pengaturan'
];

app.get(['/checkout', '/checkout/'], (_req, res) => {
  res.sendFile(path.join(__dirname, 'checkout', 'index.html'));
});

const legalPages = [
  'syarat-ketentuan',
  'kebijakan-privasi',
  'kebijakan-cookie'
];

legalPages.forEach((page) => {
  app.get([`/${page}`, `/${page}/`], (_req, res) => {
    res.sendFile(path.join(__dirname, page, 'index.html'));
  });
});

app.get(['/admin', '/admin/'], (_req, res) => {
  res.sendFile(path.join(__dirname, 'admin', 'index.html'));
});

adminSections.forEach((section) => {
  app.get([`/admin/${section}`, `/admin/${section}/`], (_req, res) => {
    res.sendFile(path.join(__dirname, 'admin', section, 'index.html'));
  });
});

app.use((req, res, next) => {
  if (req.method === 'GET' && !path.extname(req.path)) {
    return res.sendFile(path.join(__dirname, 'index.html'));
  }
  next();
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Toko Emas Mekar server listening on http://0.0.0.0:${PORT}`);
});
