# Godot UI Router

A web-style routing system for Godot UI. Instead of hardcoding scene paths on every button, pages emit small **payloads** (route IDs). A central router resolves them from a route table and handles scene swapping, fallbacks, caching, and history.

Built as a demo "fake browser", the routing layer is reusable for menu-heavy games, tools, settings hubs, or nested UIs.

**Godot Version:** 4.7

---

## The Idea

Normally, a button directly references which scene to open. With **Godot UI Router**, a button only knows a short identifier like `cool_fact`. The page doesn't load scenes, doesn't reference the router directly, and doesn't care whether that route is cached, missing, or remapped.

> **Pages send keywords, not scene paths.**

```
PayloadButton ──> Payload ("cool_fact") ──> Router ──> Route Table Lookup ──> SceneFactory ──> CacheManager ──> Cache / Destroy
```

---

## Status

**Prototype / Playground** — sandbox project under active development, not yet packaged as a polished add-on.

---

## Features

- **Payload-based navigation** – Pages emit route IDs resolved via a central route table.
- **Graceful fallbacks** – Unknown routes route to a 404 page; missing scenes display a default fallback view.
- **Per-page cache policies** – Fine-grained control over node lifecycles upon navigation.
- **State-preserving cache** – Restores active cached nodes directly rather than recreating them.
- **Page lifecycle control** – Allows pages to explicitly request immediate or delayed self-destruction.
- **Back / History stack** – Built-in browser-style navigation stack.
- **Nested routers** – Support for modular sub-routing.

### Work in Progress (WIP)
- [ ] **Route aliases** – Map multiple payload keys to a single target page.
- [ ] **Path params / Query strings** – Pass dynamic context and parameters into target pages.
- [ ] **Dependency Injection (DI)** – Automatically inject dependencies into instantiated pages.

---

## Project Structure

```text
├── main.tscn                     # Demo shell (browser chrome + wiring)
├── page.gd                       # Base class for all pages
├── router/
│   ├── router.gd                 # Payload → route resolution logic
│   ├── route.gd                  # Route resource definition
│   ├── routes.tres               # ResourceGroup (loads all routes)
│   └── routes/                   # Folder containing individual route resources (.tres)
├── engine/
│   ├── page_manager.gd           # CacheManager - handles scene swapping & caching
│   ├── scene_factory.gd          # Instantiates/retrieves scenes via CacheManager
│   ├── page_stacks.gd            # Navigation history & back stack management
│   └── payload_resolver.gd       # Auto-wires new page nodes to the router
├── pages/                        # Page scene implementations (.tscn)
├── utils/
│   ├── button_with_payload.gd    # PayloadButton UI node
│   └── visit_page.gd             # Address bar visit button logic
└── addons/
    └── godot_resource_groups/    # Dependency for batch route loading
```

---

## Quick Start

1. Open the project in **Godot 4.7**.
2. Run `main.tscn`.
3. Click links on the home page, enter routes into the address bar, or use the back button.

### Demo Pages

| Route | What it demonstrates |
| :--- | :--- |
| `main` | Home page with navigation links |
| `cool_fact` | Simple, stateless route navigation |
| `dvd_godot` | Animated page component |
| `cached_page` | `ALWAYS_KEEP` – Timer state continues running while navigated away |
| `progress_bar` | `KEEP_IF_PROCESSING` – Stays cached only while active work runs |
| `wrong_route` | Route exists, but lacks a linked scene (triggers default fallback) |
| `this_link_in_broken` | Unknown route key (triggers 404 fallback) |

---

## Adding a New Page

### 1. Create the Page Scene
Attach a script extending `Page` (`page.gd`) to your scene root:

```gdscript
extends Page
# or: class_name Page
```

Add child nodes using `PayloadButton` and assign the payload export in the inspector (or script):

```gdscript
payload = &"my_new_page"
```

### 2. Create a Route Resource
Create a new `Route` resource at `router/routes/my_new_page.tres`:
- `id`: `my_new_page`
- `scene`: Link your page scene
- `cache_policy`: Select a policy (see below)

### 3. Register the Route
Add the path of your new `.tres` resource into `router/routes.tres` (`ResourceGroup` paths array).

### 4. Link to the Page
From any other page, add a `PayloadButton` with `payload = &"my_new_page"`. No explicit code wiring is required — `Page` auto-connects payload buttons, and `PayloadResolver` binds new pages to the central router.

---

## Cache Policies

Cache behavior is configured per `Route` resource:

| Policy | Behavior on Leave |
| :--- | :--- |
| `ALWAYS_FREE` | Immediately frees and destroys the page node. |
| `ALWAYS_KEEP` | Reparents the node to a hidden cache container. Restores the exact instance upon returning. Call `request_destroy()` or `request_delayed_destroy()` manually to free. |
| `KEEP_IF_PROCESSING` | Keeps the page cached while `is_page_processing` is `true`. Frees the node automatically once processing completes. |

### Marking a Page as "Processing"

```gdscript
# Start long-running task
start_processing()

# Task complete
finish_processing()
```
When processing finishes, the page requests delayed destruction. If the page is already cached in the background, it is freed immediately.

### Manual Destruction

```gdscript
request_destroy()          # Frees the page immediately
request_delayed_destroy()  # Frees the page upon navigation away or while cached
```

---

## API Reference

### Route Resource (`route.gd`)

```gdscript
class_name Route 
extends Resource

@export var id: StringName
@export var scene: PackedScene
@export var deps: Array[StringName] = []      # Planned: dependency injection keys
@export var aliases: Array[StringName] = []   # Alternate payload route keys
@export var cache_policy: CachePolicy
```

---

## Dependencies

* **[godot_resource_groups](https://github.com/derkork/godot-resource-groups)** – Used for discovering and loading route resources dynamically from project subdirectories.
