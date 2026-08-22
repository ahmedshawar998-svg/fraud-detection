import { Router } from 'express';
import { login, setup } from '../controllers/auth.controller';
import { authenticate } from '../middlewares/auth.middleware';

const router = Router();

router.post('/login', login);
router.post('/setup', setup);

router.get('/me', authenticate, (req, res) => {
  res.json({ success: true, user: req.user });
});

export default router;
