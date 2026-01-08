
# Project Blueprint: Courier Service App

## Overview

This document outlines the architecture, features, and design of a Flutter-based courier service application. The app allows users to book shipments, track packages, and manage their deliveries.

## Implemented Features & Design

### Core Functionality

*   **User Authentication**: Users can sign up and sign in using Firebase Authentication.
*   **Booking**: Users can book a new shipment by providing sender, receiver, and package details.
*   **Payment**: A payment screen calculates the fare and simulates a payment process.
*   **Tracking**: Users can track their shipments using a unique tracking ID.
*   **Delivery Dashboard**: A dashboard displays all active shipments for delivery personnel.

### Architecture

*   **State Management**: `provider` is used for managing application state, including authentication and theme.
*   **Routing**: `go_router` is used for declarative navigation, providing a clean and organized routing structure.
*   **Data Models**: Clear data models (`UserModel`, `OrderModel`) are used to represent application data.
*   **Repositories**: Repositories (`AuthRepository`, `UserRepository`, `BookingRepository`) abstract data sources and provide a clean API for data access.

### Design

*   **Theme**: The app uses a Material 3 theme with a custom color scheme and typography.
*   **UI Components**: The UI is built with a combination of standard and custom widgets to create a user-friendly experience.
*   **Layout**: The app uses a responsive layout that adapts to different screen sizes.

## Current Task: New Features & UI Enhancements

The following new features and improvements will be implemented:

### 1. Custom Tracking ID Generation

*   **Format**: The tracking ID will be generated using the following format: `ST<PINCODE><5-DIGIT-MOBILE>`
    *   `ST`: The first two letters of the receiver's state (e.g., 'DL' for 'Delhi').
    *   `PINCODE`: The receiver's 6-digit pincode.
    *   `5-DIGIT-MOBILE`: The first 5 digits of the receiver's mobile number.
*   **Implementation**: This custom ID will be used as the document ID for the order in Firestore, allowing for direct and efficient lookups.

### 2. Enhanced Package Tracking

*   The tracking screen will be updated to allow users to search for packages using the new custom tracking ID.
*   The screen will display the real-time status of the package as updated by the delivery personnel.

### 3. Delivery Status Management

*   The `DeliveryDashboardScreen` will be enhanced to allow delivery personnel to update the status of an order (e.g., 'Out for Delivery', 'Delivered', 'Delayed').
*   These status updates will be immediately reflected in the package tracking details for the user.

### 4. UI Text Update

*   The text on the main booking button on the home screen will be changed from "Book a Delivery" to "Book a Parcel" to better reflect the service offered.

