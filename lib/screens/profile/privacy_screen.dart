import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/buttons.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const _sections = [
    'Бид таны хувийн нууцыг хамгаалах, хувийн мэдээллийн аюулгүй байдлыг хангах үүрэг хүлээдэг. Энэхүү бодлого нь манай ажлын зарын платформыг ашиглах үед таны мэдээллийг хэрхэн цуглуулж, ашиглаж, хамгаалж байгааг тайлбарлана.',
    'Бид таны бүртгэл үүсгэх, ажилд өргөдөл өгөх, тусламж хүсэх үед өөрийн гараар оруулсан мэдээллийг цуглуулдаг. Үүнд таны нэр, и-мэйл хаяг, утасны дугаар болон бусад мэргэжлийн мэдээлэл багтаж болно.',
    'Бид таны мэдээллийг үйлчилгээгээ хүргэх, сайжруулах, ажлын боломжийг тохируулах, танд мэдэгдэл илгээх, платформын аюулгүй байдлыг хангахад ашиглана. Бид таны хувийн мэдээллийг гуравдагч этгээдэд худалддаггүй.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop()), title: const Text('Нууцлалын бодлого')),
      body: Column(children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.all(20), children: [
            for (final s in _sections) Padding(padding: const EdgeInsets.only(bottom: 20), child: Text(s, style: const TextStyle(height: 1.6, fontSize: 13))),
          ]),
        ),
        SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: GradientButton(label: 'Хаах', onPressed: () => context.pop()))),
      ]),
    );
  }
}
