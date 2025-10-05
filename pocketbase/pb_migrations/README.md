# PocketBase Migrations

This directory contains database migrations that are shared across all environments (dev, test, setup).

## How Migrations Work

Migrations are JavaScript files that define your database schema:
- Collections (tables)
- Fields (columns) 
- Indexes
- Settings

## Migration File Structure

Migration files are named with timestamps and generated automatically:
```
1674567890_created_users.js
1674567891_added_posts_collection.js
```

## Creating Migrations

### Method 1: Admin UI (Recommended for Dev)
1. Start your dev server: `./pb.sh dev`
2. Go to Admin UI: `http://127.0.0.1:8090/_/`
3. Create collections, fields, etc. through the UI
4. PocketBase automatically generates migration files

### Method 2: Manual Migration Files
Create files manually in this directory:

```javascript
// Example: 1674567890_example_migration.js
migrate((db) => {
  const collection = new Collection({
    "id": "users",
    "name": "users",
    "type": "auth",
    "system": false,
    "schema": [
      {
        "id": "users_name",
        "name": "name", 
        "type": "text",
        "required": false,
        "unique": false
      }
    ]
  })

  return Dao(db).saveCollection(collection)
}, (db) => {
  // Rollback logic
  const dao = new Dao(db);
  const collection = dao.findCollectionByNameOrId("users");
  return dao.deleteCollection(collection);
})
```

## Environment Behavior

- **Dev**: Migrations persist, manual schema changes via UI generate new migrations
- **Test**: Migrations run on fresh database each time
- **Setup/CI**: Migrations ensure consistent schema in automated environments

## Best Practices

1. **Always use migrations** for schema changes in production
2. **Test migrations** in test environment before deploying
3. **Don't edit existing migrations** - create new ones for changes
4. **Keep migrations small** and focused on single changes
5. **Add descriptive names** to migration files

## Migration Commands

```bash
# Check migration status
./pb.sh dev status

# Fresh test environment (runs all migrations)
./pb.sh test reset
```
