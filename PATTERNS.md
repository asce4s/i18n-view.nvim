# Comprehensive Pattern Reference

This document lists all i18n patterns supported by i18n-view.nvim.

## Overview

The plugin supports **50+ pattern variations** across multiple frameworks and i18n libraries.

## Pattern Categories

### 1. React i18next Patterns

#### With Namespace (namespace:key format)

| Pattern | Example | Description |
|---------|---------|-------------|
| `t('namespace:key')` | `t('common:welcome')` | Single quotes |
| `t("namespace:key")` | `t("common:welcome")` | Double quotes |
| `t(\`namespace:key\`)` | `t(\`common:welcome\`)` | Template literals |
| `i18n.t('namespace:key')` | `i18n.t('auth:login')` | i18n object method |
| `i18n.t(\`namespace:key\`)` | `i18n.t(\`auth:login\`)` | i18n with template literals |
| `i18next.t('namespace:key')` | `i18next.t('common:title')` | i18next object method |
| `i18next.t(\`namespace:key\`)` | `i18next.t(\`common:title\`)` | i18next with template literals |
| `{t('namespace:key')}` | `{t('home:greeting')}` | JSX expression |
| `{t(\`namespace:key\`)}` | `{t(\`home:greeting\`)}` | JSX with template literals |
| `t('namespace:key', {...})` | `t('msg:count', { count: 5 })` | With options object |

#### Without Namespace (uses default_namespace config)

| Pattern | Example | Description |
|---------|---------|-------------|
| `t('key')` | `t('welcome')` | Single quotes |
| `t("key")` | `t("welcome")` | Double quotes |
| `t(\`key\`)` | `t(\`welcome\`)` | Template literals |
| `i18n.t('key')` | `i18n.t('login')` | i18n object method |
| `i18n.t(\`key\`)` | `i18n.t(\`login\`)` | i18n with template literals |
| `i18next.t('key')` | `i18next.t('title')` | i18next object method |
| `i18next.t(\`key\`)` | `i18next.t(\`title\`)` | i18next with template literals |
| `{t('key')}` | `{t('greeting')}` | JSX expression |
| `{t(\`key\`)}` | `{t(\`greeting\`)}` | JSX with template literals |
| `t('key', {...})` | `t('count', { count: 5 })` | With options object |

#### Trans Component

| Pattern | Example | Description |
|---------|---------|-------------|
| `<Trans i18nKey="namespace:key" />` | `<Trans i18nKey="common:welcome" />` | With namespace |
| `<Trans i18nKey={"namespace:key"} />` | `<Trans i18nKey={"auth:login"} />` | JSX expression |
| `<Trans i18nKey="key" />` | `<Trans i18nKey="welcome" />` | Without namespace |
| `<Trans i18nKey={"key"} />` | `<Trans i18nKey={"login"} />` | JSX without namespace |

### 2. Vue i18n Patterns

#### With Namespace

| Pattern | Example | Description |
|---------|---------|-------------|
| `{{ $t('namespace:key') }}` | `{{ $t('common:welcome') }}` | Standard Vue i18n |
| `{{ $t(\`namespace:key\`) }}` | `{{ $t(\`common:welcome\`) }}` | With template literals |
| `{{ $tc('namespace:key', count) }}` | `{{ $tc('items:count', 5) }}` | Pluralization |

#### Without Namespace

| Pattern | Example | Description |
|---------|---------|-------------|
| `{{ $t('key') }}` | `{{ $t('welcome') }}` | Standard Vue i18n |
| `{{ $t(\`key\`) }}` | `{{ $t(\`welcome\`) }}` | With template literals |
| `{{ $tc('key', count) }}` | `{{ $tc('items', 5) }}` | Pluralization |

### 3. Svelte i18n Patterns

#### With Namespace

| Pattern | Example | Description |
|---------|---------|-------------|
| `{$_('namespace:key')}` | `{$_('common:welcome')}` | Single quotes |
| `{$_(\`namespace:key\`)}` | `{$_(\`common:welcome\`)}` | Template literals |

#### Without Namespace

| Pattern | Example | Description |
|---------|---------|-------------|
| `{$_('key')}` | `{$_('welcome')}` | Single quotes |
| `{$_(\`key\`)}` | `{$_(\`welcome\`)}` | Template literals |

### 4. Gettext-style Patterns

#### With Namespace

| Pattern | Example | Description |
|---------|---------|-------------|
| `_('namespace:key')` | `_('common:welcome')` | Underscore function |
| `_(\`namespace:key\`)` | `_(\`common:welcome\`)` | With template literals |

#### Without Namespace

| Pattern | Example | Description |
|---------|---------|-------------|
| `_('key')` | `_('welcome')` | Underscore function |
| `_(\`key\`)` | `_(\`welcome\`)` | With template literals |

### 5. Multi-line Patterns

All the above patterns also work across multiple lines:

```typescript
// React
t(
  'common:welcome'
)

i18n.t(
  "auth:login"
)

// Vue
$t(
  'common:greeting'
)

// Svelte
{$_(
  'common:welcome'
)}

// Gettext
_(
  'common:message'
)
```

## Key Format Support

### Nested Keys

The plugin supports deeply nested key paths:

```typescript
t('user.profile.name')
t('settings.account.security.password')
t('data.items.0.title')
```

### Keys with Numbers

```typescript
t('section0.title')
t('items.0.name')
t('tabs.2.label')
```

### Keys with Special Characters

- **Hyphens**: `t('my-key')`, `t('button-text')`
- **Underscores**: `t('my_key')`, `t('button_text')`
- **Dots**: `t('nested.key.path')`
- **Mixed**: `t('user_profile.settings-menu.item0')`

## Namespace Configuration

### With Namespace Separator

Use the colon (`:`) to specify the namespace (translation file):

```typescript
t('common:welcome')    // Loads from common.json
t('auth:login')        // Loads from auth.json
t('home:greeting')     // Loads from home.json
```

### Without Namespace Separator

When no namespace is specified, the `default_namespace` config is used (default: `"common"`):

```typescript
t('welcome')           // Uses default_namespace (e.g., common.json)
t('buttons.submit')    // Uses default_namespace

// Configure default namespace:
require('i18n-view').setup({
  default_namespace = "translations",  -- Now uses translations.json
})
```

## Quote Styles

All patterns support three quote styles:

1. **Single quotes**: `t('key')`
2. **Double quotes**: `t("key")`
3. **Template literals**: `t(\`key\`)`

## Adding Custom Patterns

You can add custom patterns via the config:

```lua
require("i18n-view").setup({
  patterns = {
    -- Add your custom patterns here (with namespace)
    "myT%(['\"]([%w_-]+):([%w%.%d_-]+)['\"]%)",
  },
  patterns_no_namespace = {
    -- Add your custom patterns here (without namespace)
    "myT%(['\"]([%w%.%d_-]+)['\"]%)",
  },
})
```

## Pattern Priority

When multiple patterns could match the same text, the plugin:
1. Tries patterns with namespace first
2. Falls back to patterns without namespace
3. Uses the first successful match
4. Avoids duplicate overlays at the same position

## Examples by Framework

### React + react-i18next

```typescript
import { useTranslation } from 'react-i18next';

function App() {
  const { t, i18n } = useTranslation();
  
  return (
    <>
      <h1>{t('common:welcome')}</h1>
      <p>{i18n.t('home:description')}</p>
      <button>{t('buttons.submit')}</button>
      <Trans i18nKey="common:greeting" />
    </>
  );
}
```

### Vue + vue-i18n

```vue
<template>
  <div>
    <h1>{{ $t('common:welcome') }}</h1>
    <p>{{ $t('home:description') }}</p>
    <span>{{ $tc('items:count', itemCount) }}</span>
  </div>
</template>
```

### Svelte + svelte-i18n

```svelte
<script>
  import { _ } from 'svelte-i18n';
</script>

<div>
  <h1>{$_('common:welcome')}</h1>
  <p>{$_('home:description')}</p>
</div>
```

### JavaScript with Gettext-style

```javascript
// Works with various i18n libraries that use _ function
const message = _('common:welcome');
const error = _('errors.validation');
```

## Troubleshooting Patterns

### Pattern Not Detected?

1. **Enable verbose mode**: `:I18nVerbose`
2. **Check the pattern**: Make sure your code matches one of the supported patterns
3. **Check namespace**: If using namespace, verify the file exists at `{path}/{locale}/{namespace}.json`
4. **Force show**: Use `:I18nShow` to immediately display overlays
5. **Add custom pattern**: If your pattern is unique, add it via config

### Translation Not Found?

1. **Verify file path**: Check that `{path}/{locale}/{file}.json` exists
2. **Check key path**: Verify the nested key exists in the JSON file
3. **Clear cache**: Run `:I18nClearCache` and `:I18nReload`
4. **Check locale**: Verify current locale with `:I18nStatus`

## Pattern Statistics

- **Total pattern variations**: 50+
- **Frameworks supported**: 5+ (React, Vue, Svelte, Next.js, Gettext-style)
- **Quote styles**: 3 (single, double, template literals)
- **Namespace modes**: 2 (with/without namespace)
- **Multi-line support**: Yes
- **Extensible**: Yes (custom patterns via config)
