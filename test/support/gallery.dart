import 'package:material_ui/material_ui.dart';
import 'package:msrofy/core/context.dart';
import 'package:msrofy/core/theme/app_theme.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/app_button.dart';
import 'package:msrofy/ui/app_logo.dart';
import 'package:msrofy/ui/app_screen.dart';
import 'package:msrofy/ui/app_text_field.dart';
import 'package:msrofy/ui/category_disk.dart';
import 'package:msrofy/ui/choice_pill.dart';
import 'package:msrofy/ui/circle_button.dart';
import 'package:msrofy/ui/money_field.dart';
import 'package:msrofy/ui/money_text.dart';
import 'package:msrofy/ui/page_header.dart';
import 'package:msrofy/ui/progress_bar.dart';
import 'package:msrofy/ui/segmented_choice.dart';
import 'package:msrofy/ui/settings_row.dart';
import 'package:msrofy/ui/surface_card.dart';
import 'package:msrofy/ui/wallet_card.dart';

/// All shared widgets on one page, with texts from the mockups.
class Gallery extends StatefulWidget {
  const Gallery({super.key});

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  final _name = TextEditingController(text: 'كاش');

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppScreen(
      header: PageHeader(
        'الإحصائيات',
        'كل أموالك في مكان واحد',
        action: CircleButton('filter', 'فلترة', () {}, dot: true),
      ),
      bottom: AppButton('حفظ', () {}),
      slivers: [
        for (final child in [
          SubHeader(
            'تعديل الحركة',
            close: true,
            action: CircleButton('trash', 'حذف', () {}, color: t.danger),
          ),
          const SubHeader('سياسة الخصوصية'),
          const AppLogo(size: 96),
          SegmentedChoice<int>(
            label: 'النوع',
            options: const [(0, 'مصروف'), (1, 'دخل'), (2, 'تحويل')],
            selected: 0,
            onChanged: (_) {},
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ChoicePill('الكل', selected: false, onTap: () {}),
              ChoicePill(
                'مطاعم وقهوة',
                icon: 'food',
                selected: true,
                onTap: () {},
              ),
            ],
          ),
          MoneyText(
            2378500,
            showCurrency: true,
            style: appText(38, 50, FontWeight.w600),
          ),
          for (final color in WalletColor.values)
            WalletCard(
              name: 'محفظة الراتب والمصاريف',
              color: color,
              balance: color == WalletColor.sand ? -999999999999 : 742000,
              caption: 'لا مصروف هذا الشهر',
              onTap: () {},
            ),
          SurfaceCard(
            child: Column(
              children: [
                SettingsRow(icon: 'tag', label: 'الفئات', onTap: () {}),
                const SettingsRow(
                  icon: 'coins',
                  label: 'العملة',
                  hint: 'ثابتة بعد تسجيل البيانات',
                  value: 'دينار عراقي',
                ),
                SettingsRow(
                  icon: 'trash',
                  label: 'حذف كل البيانات',
                  color: t.danger,
                  isLast: true,
                  onTap: () {},
                ),
              ],
            ),
          ),
          Row(
            spacing: 8,
            children: [
              for (final (icon, color) in [
                ('cart', CategoryColor.orange),
                ('food', CategoryColor.aqua),
                ('car', CategoryColor.yellow),
                ('house2', CategoryColor.blue),
                ('bill', CategoryColor.pink),
              ])
                CategoryDisk(icon: icon, color: color),
            ],
          ),
          ProgressBar(percent: 78, color: t.accent),
          AppTextField(
            label: 'اسم المحفظة',
            controller: _name,
            helper: 'يظهر على البطاقة',
          ),
          MoneyField(label: 'المبلغ', initial: 150000, onChanged: (_) {}),
          AppButton('معطّل', null),
          AppButton(
            'تحويل بين محفظتين',
            () {},
            kind: AppButtonKind.secondary,
            icon: 'swap',
          ),
          AppButton('حذف', () {}, kind: AppButtonKind.danger),
          AppButton('تخطَّ الآن', () {}, kind: AppButtonKind.text),
        ])
          SliverToBoxAdapter(child: child),
      ],
    );
  }
}
