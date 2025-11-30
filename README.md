# Tailor Assistant App

A premium, offline-first Flutter mobile application for tailors to manage customers, measurements, jobs, and finances.

## Features

- **Customer Management**: Register customers, store measurements (Male/Female/Child/Native), and track history.
- **Measurement System**: Flexible measurement templates and custom fields.
- **Job Management**: Track jobs, set delivery dates, and get reminders.
- **Portfolio Gallery**: Store and categorize images of completed work.
- **AI Inspiration**: Browse trending styles for inspiration.
- **Reporting**: Generate PDF e-receipts and track monthly revenue.
- **Offline-First**: Built with Hive for local data persistence.

## Tech Stack

- **Flutter**: UI Framework
- **Riverpod**: State Management
- **Hive**: Local Database
- **GoRouter**: Navigation
- **PDF**: Receipt Generation
- **Mailer**: SMTP Email Integration
- **FL Chart**: Revenue Charts

## Setup

1.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```

2.  **Generate Adapters**:
    ```bash
    dart run build_runner build --delete-conflicting-outputs
    ```

3.  **Run App**:
    ```bash
    flutter run
    ```

## Architecture

The project follows Clean Architecture principles:
- `core`: Shared utilities, theme, and services.
- `features`: Feature-specific code (domain, data, presentation).
