const express = require('express');
const router = express.Router();
const adminWebController = require('../controllers/adminWebController');
const { requireAdminWeb } = require('../middlewares/adminAuthMiddleware');

// Auth Admin Web
router.get('/login', adminWebController.getLogin);
router.post('/login', adminWebController.postLogin);
router.get('/logout', adminWebController.logout);

// Protected Admin Web Pages
router.get('/', requireAdminWeb, (req, res) => res.redirect('/admin/dashboard'));
router.get('/dashboard', requireAdminWeb, adminWebController.getDashboard);
router.get('/stores', requireAdminWeb, adminWebController.getStores);
router.post('/stores/:id/verify', requireAdminWeb, adminWebController.postVerifyStore);
router.post('/stores/:id/reject', requireAdminWeb, adminWebController.postRejectStore);
router.get('/users', requireAdminWeb, adminWebController.getUsers);
router.post('/users/:id/toggle-status', requireAdminWeb, adminWebController.postToggleUserStatus);
router.get('/orders', requireAdminWeb, adminWebController.getOrders);

module.exports = router;
