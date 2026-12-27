import 'package:flutter/material.dart';
import 'package:my_toastify/my_toastify.dart';

import 'demo_catalog.dart';

List<DemoSection> buildLiveToastDemoSections(ToastifyController controller) => [
      DemoSection(
        title: 'Live toasts',
        description:
            'Update a toast while it is visible, follow a Future, or draw your '
            'own toast body.',
        examples: [
          DemoExample(
            title: 'Upload with progress',
            description: 'One toast goes from 0% to its final result.',
            note: 'Uses ToastHandle.update.',
            onRun: (_) => showUploadProgress(controller),
          ),
          DemoExample(
            title: 'Follow a successful request',
            description: 'A loading toast turns into a success message.',
            note: 'Uses ToastifyController.promise.',
            onRun: (_) => showSuccessfulRequest(controller),
          ),
          DemoExample(
            title: 'Follow a failing request',
            description: 'A loading toast turns into an error message.',
            onRun: (_) => showFailingRequest(controller),
          ),
          DemoExample(
            title: 'Custom toast body',
            description:
                'Replaces the built-in card but keeps timing and swiping.',
            note: 'Uses the builder parameter.',
            onRun: (_) => showCustomToast(controller),
          ),
        ],
      ),
    ];

Future<void> showUploadProgress(ToastifyController controller) async {
  final id = controller.show(
    title: 'Uploading photos',
    message: 'Starting...',
    type: ToastType.loading,
    progress: 0,
  );
  final upload = controller.handleOf(id);

  for (var percent = 20; percent <= 100; percent += 20) {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    upload?.update(message: '$percent% uploaded', progress: percent / 100);
  }

  upload?.update(
    title: 'Upload complete',
    message: 'All photos are ready to view.',
    type: ToastType.success,
  );
}

void showSuccessfulRequest(ToastifyController controller) {
  controller.promise(
    Future.delayed(const Duration(seconds: 2), () => 12),
    loading: 'Loading messages...',
    success: (count) => '$count new messages.',
    error: (error) => 'Could not load messages: $error',
  );
}

void showFailingRequest(ToastifyController controller) {
  controller.promise<int>(
    Future.delayed(const Duration(seconds: 2), () => throw 'no connection'),
    loading: 'Loading messages...',
    success: (count) => '$count new messages.',
    error: (error) => 'Could not load messages: $error',
  );
}

void showCustomToast(ToastifyController controller) {
  controller.show(
    title: 'Mya',
    message: 'Are we still on for lunch?',
    maxWidth: 360,
    builder: (context, toast, handle) => Card(
      child: ListTile(
        leading: const CircleAvatar(child: Text('M')),
        title: Text(toast.title!),
        subtitle: Text(toast.message),
        trailing: IconButton(
          tooltip: 'Dismiss',
          onPressed: handle.dismiss,
          icon: const Icon(Icons.close),
        ),
      ),
    ),
  );
}
