## Install the packaged file, run every test block and check that the help renders.
pkg ("install", "dist/workshop-units-1.0.0.tar.gz");
pkg ("load", "workshop-units");
bad = 0;
for f = {"convert_unit", "nearest_inch", "workshop_units"}
  [n, nmax] = test (which (f{1}), "quiet");
  [txt, fmt] = get_help_text (f{1});
  [h, status] = __makeinfo__ (txt, "plain text");
  printf ("%-20s %d of %d tests, help %d characters\n", f{1}, n, nmax, numel (h));
  if (n != nmax || nmax == 0 || status != 0)
    bad++;
  endif
endfor
printf ("described functions:\n");
pkg ("describe", "workshop-units");
exit (bad > 0);
