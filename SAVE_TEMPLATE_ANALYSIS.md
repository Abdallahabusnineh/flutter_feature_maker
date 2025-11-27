# Save-Template Command Analysis & Improvements

## How It Currently Works

The `save-template` command allows users to create custom folder structure templates that can be reused when creating new features.

### Current Workflow

1. **Enter Template Name**
   - User provides a unique name for the template
   - System validates it's not a built-in template name
   - Warns if template already exists (offers overwrite option)

2. **Define Folder Structure**
   - User enters folder paths one per line
   - Press Enter twice to finish input
   - Paths are relative to `lib/features/{feature_name}/`
   - Can use `{STATE_MANAGEMENT}` placeholder

3. **Validation**
   - Validates each folder path (no special characters, absolute paths, etc.)
   - Detects duplicate paths
   - Warns if no `{STATE_MANAGEMENT}` placeholder is used

4. **Preview & Confirm**
   - Shows tree structure preview
   - Displays folder count and state management usage
   - User confirms to save

5. **Save**
   - Template saved to `.feature_maker_templates.json`
   - Available for use with `create` command

### Example Usage

```bash
$ dart run bin/feature_maker.dart save-template

📝 Enter template name: MyCustomTemplate

📁 Enter folder paths (one per line, press Enter twice to finish):

> data/models
> data/repositories
> presentation/{STATE_MANAGEMENT}
> presentation/screens
> presentation/widgets
> 

📋 Template Preview: "MyCustomTemplate"
...
💾 Save this template? (y/n): y
```

## Current Strengths ✅

1. **Good Validation**
   - Prevents invalid paths
   - Detects duplicates
   - Warns about missing state management placeholder

2. **Clear Preview**
   - Tree structure visualization
   - Shows what will be created
   - Highlights placeholders

3. **Safety Features**
   - Confirmation before saving
   - Overwrite protection
   - Cannot override built-in templates

4. **Helpful Guidance**
   - Common patterns shown
   - Tips provided
   - Examples given

## Suggested Improvements 🚀

### 1. **Interactive Template Builder Mode**

**Problem**: Typing paths one by one can be tedious and error-prone.

**Solution**: Add an interactive mode with options:

```
📝 How would you like to create your template?
   1. Manual entry (current method)
   2. Start from existing template
   3. Import from existing feature folder
   4. Interactive builder (guided)

Choose option (1-4):
```

**Benefits**:
- Faster template creation
- Less typing errors
- Learn from existing structures

### 2. **Start from Existing Template**

Allow users to base their custom template on a built-in one:

```
📝 Start from existing template? (y/n): y

Available templates:
   1. Clean
   2. MVC
   3. MVVM
   4. CLEAN_SIMPLE

Select base template (1-4): 1

✓ Loaded Clean template structure
📝 Now you can add/remove/modify folders:
   Commands:
   - add <path>     : Add a new folder
   - remove <path>  : Remove a folder
   - list           : Show current structure
   - done           : Finish editing
```

### 3. **Import from Existing Feature**

Scan an existing feature folder and create a template from it:

```
📁 Import structure from existing feature? (y/n): y

📝 Enter path to feature folder: lib/features/authentication

✓ Found structure:
  - data/models
  - data/repositories
  - presentation/bloc
  - presentation/screens
  - presentation/widgets

🔄 Replace 'bloc' with {STATE_MANAGEMENT}? (y/n): y

✓ Template structure ready!
```

### 4. **Template Categories/Tags**

Add metadata to templates:

```
📝 Enter template name: MyApiTemplate

🏷️  Add category (optional): API Features

📝 Add description (optional): Template for features that consume REST APIs

🏷️  Add tags (comma-separated, optional): api, rest, network
```

**Benefits**:
- Better organization
- Easier to find templates
- Self-documenting

### 5. **Validation Enhancements**

Add more intelligent validation:

- **Suggest common folders**: If user types `presentation/screen`, suggest `presentation/screens`
- **Detect common mistakes**: Warn about `bloc` instead of `{STATE_MANAGEMENT}`
- **Path completion**: Auto-complete common paths
- **Consistency checks**: Warn if mixing conventions (e.g., `data/models` but `ui/screens` instead of `presentation/screens`)

### 6. **Template Testing**

Allow users to test their template before saving:

```
💾 Save this template? (y/n): 
   s - Save
   t - Test (create sample feature)
   e - Edit
   c - Cancel

Choice: t

🧪 Creating test feature with your template...
✓ Test feature created in: /tmp/test_feature_xyz
📂 Review the structure and press Enter to continue...
```

### 7. **Batch Folder Input**

Allow pasting multiple paths at once:

```
📝 Your folders:
   💡 Tip: You can paste multiple paths at once

> data/models, data/repositories, presentation/{STATE_MANAGEMENT}, presentation/screens

✓ Parsed 4 folders
```

### 8. **Visual Structure Editor**

For advanced users, provide a visual editor:

```
📋 Current Structure:
  [1] data/
      [1.1] models/
      [1.2] repositories/
  [2] presentation/
      [2.1] {STATE_MANAGEMENT}/
      [2.2] screens/
      [2.3] widgets/

Commands:
  a - Add folder
  d - Delete folder (by number)
  m - Move folder
  r - Rename folder
  s - Save
```

### 9. **Template Sharing**

Export/import templates as JSON:

```
💾 Template saved!

📤 Export options:
   1. Save to file (for sharing)
   2. Copy to clipboard
   3. Generate share link

Choose option (1-3):
```

### 10. **Smart Defaults**

Provide quick-start templates:

```
📝 Enter template name: 

💡 Quick templates:
   q1 - Basic (data + ui)
   q2 - API Feature (data + domain + ui)
   q3 - Minimal (just ui)
   
   Or enter custom name:
```

## Priority Improvements (Quick Wins)

### High Priority 🔥

1. **Start from existing template** - Easy to implement, huge UX improvement
2. **Batch folder input** - Simple parsing change, saves time
3. **Better error messages** - Improve existing validation messages
4. **Template description field** - Add one optional field for documentation

### Medium Priority ⭐

5. **Import from existing feature** - Requires folder scanning logic
6. **Template testing** - Needs temporary feature creation
7. **Smart suggestions** - Requires pattern matching logic

### Low Priority (Nice to Have) 💡

8. **Visual structure editor** - Complex UI, but powerful
9. **Template sharing** - Needs export/import logic
10. **Categories/tags** - Requires data model changes

## Implementation Recommendations

### Phase 1: Quick Wins (1-2 days)
- Add "start from existing template" option
- Add template description field
- Improve validation messages
- Add batch folder input support

### Phase 2: Enhanced UX (3-5 days)
- Import from existing feature
- Template testing mode
- Smart path suggestions

### Phase 3: Advanced Features (1-2 weeks)
- Visual structure editor
- Template sharing/export
- Categories and tags system

## Code Changes Required

### 1. Update Template Entity
```dart
class Template {
  final String name;
  final List<String> folders;
  final bool isBuiltIn;
  final String? description;  // NEW
  final String? category;     // NEW
  final List<String>? tags;   // NEW
  
  // ...
}
```

### 2. Add Template Builder Service
```dart
class TemplateBuilderService {
  Template buildFromExisting(Template base);
  Template buildFromFeatureFolder(String path);
  Future<void> testTemplate(Template template);
  // ...
}
```

### 3. Enhance SaveTemplateCommand
- Add mode selection
- Add interactive editing
- Add batch input parsing

## Summary

The `save-template` command is already functional and well-designed, but these improvements would make it significantly more user-friendly and powerful. The key is to reduce friction in template creation while maintaining the current safety and validation features.

**Recommended Next Steps**:
1. Start with Phase 1 improvements (quick wins)
2. Gather user feedback
3. Implement Phase 2 based on usage patterns
4. Consider Phase 3 for power users
