import { generateAccessToken, generateRefreshToken, verifyAccessToken } from '../utils/tokenUtils';
import jwt from 'jsonwebtoken';

describe('tokenUtils', () => {
  const testUserId = 'test-user-id-123';

  describe('generateAccessToken', () => {
    it('returns a non-empty string', () => {
      const token = generateAccessToken(testUserId);
      expect(typeof token).toBe('string');
      expect(token.length).toBeGreaterThan(0);
    });
  });

  describe('verifyAccessToken', () => {
    it('returns an object containing the correct userId for a valid token', () => {
      const token = generateAccessToken(testUserId);
      const result = verifyAccessToken(token);
      expect(result).not.toBeNull();
      expect(result!.userId).toBe(testUserId);
    });

    it('returns null for an expired token', () => {
      // Create a token that has already expired
      const secret = process.env.JWT_ACCESS_SECRET || 'default-access-secret';
      const expiredToken = jwt.sign({ userId: testUserId }, secret, { expiresIn: '0s' });

      // Small delay to ensure the token is expired
      const result = verifyAccessToken(expiredToken);
      expect(result).toBeNull();
    });

    it('returns null for a tampered token', () => {
      const token = generateAccessToken(testUserId);
      const tamperedToken = token.slice(0, -5) + 'xxxxx';
      const result = verifyAccessToken(tamperedToken);
      expect(result).toBeNull();
    });
  });

  describe('generateRefreshToken', () => {
    it('returns a non-empty string', () => {
      const token = generateRefreshToken();
      expect(typeof token).toBe('string');
      expect(token.length).toBeGreaterThan(0);
    });

    it('returns unique tokens on consecutive calls', () => {
      const token1 = generateRefreshToken();
      const token2 = generateRefreshToken();
      expect(token1).not.toBe(token2);
    });
  });
});
