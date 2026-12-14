import { build, context } from 'esbuild';

const options = {
  entryPoints: ['src/main.js'],
  bundle: true,
  outfile: 'public/app.js',
  format: 'iife',
  target: 'es2020',
  minify: true,
  logLevel: 'info',
};

// Public account-deletion page (Play Store requirement), kept separate so it
// does not load the admin panel.
const deletePage = { ...options, entryPoints: ['src/legal/delete.js'], outfile: 'public/legal/delete.js' };

if (process.argv.includes('--watch')) {
  const ctx = await context(options);
  await ctx.watch();
} else {
  await build(options);
  await build(deletePage);
}