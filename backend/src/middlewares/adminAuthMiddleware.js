const jwt = require('jsonwebtoken');
const { JWT_SECRET } = require('./authMiddleware');

function requireAdminWeb(req, res, next) {
  const token = req.cookies && req.cookies.wardis_admin_token;
  if (!token) {
    return res.redirect('/admin/login');
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    if (decoded.role !== 'admin') {
      return res.redirect('/admin/login?error=Akses+khusus+Administrator');
    }
    req.admin = decoded;
    res.locals.admin = decoded;
    next();
  } catch (err) {
    res.clearCookie('wardis_admin_token');
    return res.redirect('/admin/login?error=Sesi+telah+kedaluwarsa');
  }
}

module.exports = { requireAdminWeb };
