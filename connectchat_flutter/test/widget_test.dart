import 'package:connectchat_flutter/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens the ConnectChat screen', (tester) async {
    await tester.pumpWidget(const ConnectChatApp());

    expect(find.text('ConnectChat'), findsOneWidget);
    expect(find.text('Chưa có cuộc trò chuyện'), findsOneWidget);
  });
}
