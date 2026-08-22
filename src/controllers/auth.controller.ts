import { Request, Response } from 'express';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import { prisma } from '../config/db';
import { z } from 'zod';

const JWT_SECRET = process.env.JWT_SECRET || 'super_secret_key_change_me_in_production';

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(6),
});

export const login = async (req: Request, res: Response) => {
  try {
    const { email, password } = loginSchema.parse(req.body);

    const admin = await prisma.admin.findUnique({ where: { email } });
    if (!admin) {
      return res.status(401).json({ success: false, message: 'Invalid credentials' });
    }

    const isMatch = await bcrypt.compare(password, admin.password);
    if (!isMatch) {
      return res.status(401).json({ success: false, message: 'Invalid credentials' });
    }

    const token = jwt.sign({ id: admin.id, role: admin.role }, JWT_SECRET, { expiresIn: '1d' });

    // Log the action
    await prisma.auditLog.create({
      data: {
        action: 'LOGIN',
        adminId: admin.id,
        entity: 'Admin',
        entityId: admin.id.toString(),
        ipAddress: req.ip || req.socket.remoteAddress || 'unknown',
      },
    });

    res.json({
      success: true,
      data: {
        token,
        admin: {
          id: admin.id,
          name: admin.name,
          email: admin.email,
          role: admin.role,
        },
      },
    });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return res.status(400).json({ success: false, errors: error.errors });
    }
    res.status(500).json({ success: false, message: 'Internal server error' });
  }
};

// Temporary endpoint for setup (should be disabled in production)
export const setup = async (req: Request, res: Response) => {
  try {
    const count = await prisma.admin.count();
    if (count > 0) {
      return res.status(400).json({ success: false, message: 'Setup already completed.' });
    }

    const hashedPassword = await bcrypt.hash('admin123', 10);
    const admin = await prisma.admin.create({
      data: {
        name: 'Super Admin',
        email: 'admin@system.local',
        password: hashedPassword,
        role: 'ADMIN',
      },
    });

    res.status(201).json({ success: true, message: 'Admin created successfully.', adminId: admin.id });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Internal server error' });
  }
};
