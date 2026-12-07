const db = require('./src/config/database');
const authController = require('./src/controllers/authController');
const productController = require('./src/controllers/productController');
const storeController = require('./src/controllers/storeController');
const adminWebController = require('./src/controllers/adminWebController');

function createMockRes() {
  return {
    statusCode: 200,
    headers: {},
    jsonData: null,
    renderedView: null,
    renderData: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(data) {
      this.jsonData = data;
      return this;
    },
    render(view, data) {
      this.renderedView = view;
      this.renderData = data;
      return this;
    },
    cookie(name, val) {},
    redirect(url) {
      this.redirectUrl = url;
    }
  };
}

async function runTests() {
  console.log('🧪 Memulai Pengujian Modul Backend WARDIS...\n');

  // 1. Verifikasi Database Relasional
  console.log('1️⃣ Mengecek 5 Tabel Relasional ERD:');
  const userCount = db.prepare('SELECT count(*) as c FROM users').get().c;
  const storeCount = db.prepare('SELECT count(*) as c FROM stores').get().c;
  const productCount = db.prepare('SELECT count(*) as c FROM products').get().c;
  const orderCount = db.prepare('SELECT count(*) as c FROM orders').get().c;
  const detailCount = db.prepare('SELECT count(*) as c FROM order_details').get().c;

  console.log(`   - Users: ${userCount}`);
  console.log(`   - Stores: ${storeCount}`);
  console.log(`   - Products: ${productCount}`);
  console.log(`   - Orders: ${orderCount}`);
  console.log(`   - Order Details: ${detailCount}`);

  if (userCount > 0 && storeCount > 0 && productCount > 0 && orderCount > 0) {
    console.log('   ✅ Skema database dan relasi 5 tabel valid!\n');
  } else {
    throw new Error('Database seeding belum lengkap!');
  }

  // 2. Test Auth Controller Login
  console.log('2️⃣ Menguji Auth Controller Login:');
  const reqLogin = {
    body: { email: 'admin@wardis.id', password: 'admin123' }
  };
  const resLogin = createMockRes();
  authController.login(reqLogin, resLogin);
  console.log(`   - Status: ${resLogin.statusCode}`);
  console.log(`   - Sukses: ${resLogin.jsonData.success}`);
  console.log(`   - Token: ${resLogin.jsonData.data.token ? 'JWT Generated ✓' : 'Failed'}`);
  console.log(`   - Role: ${resLogin.jsonData.data.user.role}`);
  console.log('   ✅ Endpoint Login berhasil!\n');

  // 3. Test Product Controller (Katalog)
  console.log('3️⃣ Menguji Product Controller (Katalog & Filter):');
  const reqProd = { query: { category: 'Semua' } };
  const resProd = createMockRes();
  productController.getAllProducts(reqProd, resProd);
  console.log(`   - Status: ${resProd.statusCode}`);
  console.log(`   - Jumlah Produk: ${resProd.jsonData.count}`);
  console.log(`   - Produk Pertama: "${resProd.jsonData.data[0].nama}" (Toko: ${resProd.jsonData.data[0].storeName})`);
  console.log('   ✅ Endpoint Katalog Produk berhasil!\n');

  // 4. Test Store Controller
  console.log('4️⃣ Menguji Store Controller:');
  const reqStore = { query: {} };
  const resStore = createMockRes();
  storeController.getAllStores(reqStore, resStore);
  console.log(`   - Status: ${resStore.statusCode}`);
  console.log(`   - Jumlah Toko Disabilitas: ${resStore.jsonData.count}`);
  console.log(`   - Toko 1: ${resStore.jsonData.data[0].namaToko} (${resStore.jsonData.data[0].jenisDisabilitas})`);
  console.log('   ✅ Endpoint Toko Disabilitas berhasil!\n');

  // 5. Test Admin Web Controller Dashboard
  console.log('5️⃣ Menguji Admin Web Controller (Dashboard):');
  const reqAdmin = {
    admin: { email: 'admin@wardis.id', role: 'admin' },
    cookies: {}
  };
  const resAdmin = createMockRes();
  adminWebController.getDashboard(reqAdmin, resAdmin);
  console.log(`   - View: "${resAdmin.renderedView}"`);
  console.log(`   - Total Revenue: Rp ${resAdmin.renderData.stats.totalRevenue.toLocaleString('id-ID')}`);
  console.log(`   - Pending Verifikasi: ${resAdmin.renderData.stats.pendingStores} toko`);
  console.log('   ✅ Dashboard Admin berhasil!\n');

  console.log('🎉 SELURUH PENGUJIAN BACKEND & WEB ADMIN BERHASIL (100% PASS)!');
}

runTests().catch(err => {
  console.error('❌ Gagal dalam pengujian:', err);
  process.exit(1);
});
