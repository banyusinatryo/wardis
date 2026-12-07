const express = require('express');
const router = express.Router();

const authController = require('../controllers/authController');
const productController = require('../controllers/productController');
const storeController = require('../controllers/storeController');
const orderController = require('../controllers/orderController');
const { authenticateToken, requireRole } = require('../middlewares/authMiddleware');

// === 1. ROUTE AUTENTIKASI ===
router.post('/auth/register', authController.register);
router.post('/auth/login', authController.login);
router.get('/auth/profile', authenticateToken, authController.getProfile);

// === 2. ROUTE PRODUK ===
router.get('/products', productController.getAllProducts);
router.get('/products/:id', productController.getProductById);
router.post('/products', authenticateToken, requireRole('penjual'), productController.createProduct);
router.put('/products/:id', authenticateToken, requireRole('penjual'), productController.updateProduct);
router.delete('/products/:id', authenticateToken, requireRole('penjual'), productController.deleteProduct);

// === 3. ROUTE TOKO ===
router.get('/stores', storeController.getAllStores);
router.get('/stores/:id', storeController.getStoreById);
router.put('/stores/profile', authenticateToken, requireRole('penjual'), storeController.updateMyStore);

// === 4. ROUTE PESANAN & CHECKOUT ===
router.post('/orders', authenticateToken, orderController.createOrder);
router.get('/orders/my-orders', authenticateToken, orderController.getMyOrders);
router.get('/orders/seller-orders', authenticateToken, requireRole('penjual'), orderController.getSellerOrders);
router.patch('/orders/:id/status', authenticateToken, orderController.updateOrderStatus);

// === 5. ROUTE STATUS API ===
router.get('/health', (req, res) => {
  res.json({
    status: 'healthy',
    app: 'WARDIS REST API',
    version: '1.0.0',
    time: new Date().toISOString()
  });
});

module.exports = router;
