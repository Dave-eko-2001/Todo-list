# Daymark Tasks

Responsive todo application built with Flutter and Dart.

## Features
- Create, edit, complete, and delete tasks, with undo for deletion
- Optional notes and task priority
- All, to-do, and completed filters; search titles and notes
- Daily completion progress and responsive layout
- Local on-device persistence via shared_preferences

## Run
Install Flutter, then run:
    flutter pub get
    flutter run

## Code quality
    dart format lib
    flutter analyze

Tasks are stored in this device's app preferences and are not synchronized to a server.
