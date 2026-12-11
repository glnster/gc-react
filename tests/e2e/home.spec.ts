import { test, expect } from '@playwright/test';

test.describe('Home Page', () => {
  test('should load the home page', async ({ page }) => {
    await page.goto('/');

    // Check that the main heading is visible
    await expect(page.getByRole('heading', { name: /Welcome to GC React Scaffold/i })).toBeVisible();
  });

  test('should display the features list', async ({ page }) => {
    await page.goto('/');

    // Check that features section is visible
    const featuresHeading = page.getByRole('heading', { name: /Features/i });
    await expect(featuresHeading).toBeVisible();

    // Check for specific feature items (scoped to the list; the nav also mentions Storybook)
    const features = page.getByRole('list').filter({ hasText: /Docker containers/i });
    await expect(features.getByText(/Docker containers/i)).toBeVisible();
    await expect(features.getByText(/Hot module replacement/i)).toBeVisible();
    await expect(features.getByText(/Tailwind CSS for styling/i)).toBeVisible();
    await expect(features.getByText(/TypeScript/i)).toBeVisible();
    await expect(features.getByText(/Playwright/i)).toBeVisible();
    await expect(features.getByText(/Storybook/i)).toBeVisible();
  });

  test('should be responsive', async ({ page }) => {
    // Test mobile viewport
    await page.setViewportSize({ width: 375, height: 667 });
    await page.goto('/');

    await expect(page.getByRole('heading', { name: /Welcome to GC React Scaffold/i })).toBeVisible();

    // Test tablet viewport
    await page.setViewportSize({ width: 768, height: 1024 });
    await expect(page.getByRole('heading', { name: /Welcome to GC React Scaffold/i })).toBeVisible();

    // Test desktop viewport
    await page.setViewportSize({ width: 1920, height: 1080 });
    await expect(page.getByRole('heading', { name: /Welcome to GC React Scaffold/i })).toBeVisible();
  });

  test('should have proper page title', async ({ page }) => {
    await page.goto('/');
    await expect(page).toHaveTitle(/GC React Scaffold/i);
  });
});

