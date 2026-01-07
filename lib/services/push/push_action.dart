sealed class PushAction {
  const PushAction();
}

// refresh data
class RefreshDashboard extends PushAction { const RefreshDashboard(); }

// navigation
class OpenTransactionConfirmation extends PushAction {
  final String uniqueId;
  const OpenTransactionConfirmation(this.uniqueId);
}

// web link
class OpenWebLink extends PushAction {
  final String title, body, url;
  const OpenWebLink(this.title, this.body, this.url);
}

// dialogs / bottom sheets
class ShowApprovalUI extends PushAction {
  final String title, body, uniqueId, category;
  const ShowApprovalUI({
    required this.title,
    required this.body,
    required this.uniqueId,
    required this.category,
  });
}
