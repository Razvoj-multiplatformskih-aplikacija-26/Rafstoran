import 'package:design_tokens/design_tokens.dart' as tokens;
import 'package:jaspr/dom.dart';

String cssColor(int argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

Map<String, String> colorVariables(tokens.ColorTokens colors) => {
  '--color-primary': cssColor(colors.primary),
  '--color-on-primary': cssColor(colors.onPrimary),
  '--color-primary-container': cssColor(colors.primaryContainer),
  '--color-on-primary-container': cssColor(colors.onPrimaryContainer),
  '--color-tertiary': cssColor(colors.tertiary),
  '--color-surface': cssColor(colors.surface),
  '--color-on-surface': cssColor(colors.onSurface),
  '--color-on-surface-variant': cssColor(colors.onSurfaceVariant),
  '--color-surface-container-low': cssColor(colors.surfaceContainerLow),
  '--color-surface-container': cssColor(colors.surfaceContainer),
  '--color-outline-variant': cssColor(colors.outlineVariant),
  '--color-error': cssColor(colors.error),
};

Map<String, String> get sizeVariables => {
  '--space-sm': '${tokens.Spacing.sm}px',
  '--space-md': '${tokens.Spacing.md}px',
  '--space-lg': '${tokens.Spacing.lg}px',
  '--space-xxl': '${tokens.Spacing.xxl}px',
  '--space-huge': '${tokens.Spacing.huge}px',
  '--radius-md': '${tokens.Radii.md}px',
  '--radius-pill': '${tokens.Radii.pill}px',
  '--touch-target': '${tokens.TouchTargets.minimum}px',
  '--font-headline': "'${tokens.FontFamilies.headline}', Georgia, serif",
  '--font-body': "'${tokens.FontFamilies.body}', system-ui, sans-serif",
};

final brandStyles = [
  css(':root').styles(raw: {...colorVariables(tokens.ColorTokens.light), ...sizeVariables}),
  css.media(MediaQuery.all(prefersColorScheme: .dark), [
    css(':root').styles(raw: colorVariables(tokens.ColorTokens.dark)),
  ]),
  css('body').styles(
    margin: .zero,
    color: const Color.variable('--color-on-surface'),
    backgroundColor: const Color.variable('--color-surface'),
    raw: {'font-family': 'var(--font-body)', 'line-height': '1.5'},
  ),
  css('h1, h2, h3').styles(fontWeight: .w600, raw: {'font-family': 'var(--font-headline)', 'line-height': '1.15'}),
  css('a').styles(color: const Color.variable('--color-primary')),
  css(':focus-visible').styles(raw: {'outline': '3px solid var(--color-on-surface)', 'outline-offset': '2px'}),
  css('main').styles(
    maxWidth: 46.rem,
    padding: .symmetric(horizontal: const Unit.variable('--space-lg')),
    margin: .symmetric(horizontal: .auto),
  ),
];
