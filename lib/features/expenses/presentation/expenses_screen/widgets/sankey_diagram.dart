import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:monn/features/expenses/domain/budget_extension.dart';
import 'package:monn/features/expenses/presentation/budget_ui.dart';
import 'package:monn/features/expenses/presentation/models/expense_category.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/shared/extensions/double_ui.dart';
import 'package:monn/shared/local/database.dart';

const _kHorizontalPadding = 16.0;
const _kFontSize = 12.5;
const _kLineHeight = 1.2;
const _kBlockWidth = 8.0;
const _kBlockRadius = 4.0;
const _kFlowInset = 3.0;
const _kItemGap = 5.0;
const _kItemGroupGap = 14.0;
const _kCategoryGap = 5.0;
const _kSourceGap = 1.0;
const _kMinBlockHeight = 22.0;
const _kIncomeLabelHeight = 28.0;
const _kProportionalHeight = 230.0;
const _kLabelPadding = 9.0;
const _kAmountSpacing = 8.0;

const _kFlowOpacity = 0.40;
const _kFlowEdgeOpacity = 0.22;

class SankeyDiagram extends StatelessWidget {
  const SankeyDiagram({required this.budget, super.key});

  final BudgetEntry budget;

  @override
  Widget build(BuildContext context) {
    final categories = budget
        .toCategories(context)
        .where((category) => category.total > 0)
        .toList();
    final totalIncome = budget.freelanceIncome;

    if (categories.isEmpty || totalIncome <= 0) {
      return const SizedBox.shrink();
    }

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final layout = _SankeyLayout(width: constraints.maxWidth);
          final theme = Theme.of(context);
          final labelStyle = theme.textTheme.labelMedium!.copyWith(
            fontSize: _kFontSize,
            height: _kLineHeight,
            letterSpacing: 0,
            fontWeight: FontWeight.w500,
            color: theme.colorScheme.onSurface,
          );
          final textScaler = MediaQuery.textScalerOf(context);
          final incomeLabelHeight = textScaler.scale(_kIncomeLabelHeight);
          // Category labels take two lines: the name and the total.
          final minCategoryHeight =
              2 * _kLineHeight * textScaler.scale(_kFontSize);
          final locale = context.locale.toString();
          final pixelsPerAmount = _kProportionalHeight / budget.totalExpenses;
          final textPainter = TextPainter(
            textDirection: Directionality.of(context),
            textScaler: textScaler,
          );
          final itemHeights = <ExpenseCategoryItem, double>{};
          for (final category in categories) {
            final items = category.nonEmptyItems;
            final minItemHeight = math.max(
              textScaler.scale(_kMinBlockHeight),
              minCategoryHeight / items.length,
            );
            for (final item in items) {
              textPainter
                ..text = TextSpan(
                  text: item.amount.simpleCurrency(locale),
                  style: labelStyle.copyWith(fontWeight: FontWeight.w700),
                )
                ..layout();
              final amountWidth = math.min(
                textPainter.width,
                layout.amountMaxWidth,
              );
              textPainter
                ..text = TextSpan(text: item.name, style: labelStyle)
                ..layout(
                  maxWidth: math.max(
                    1,
                    layout.subLabelWidth - amountWidth - _kAmountSpacing,
                  ),
                );
              itemHeights[item] = math.max(
                math.max(minItemHeight, textPainter.height),
                item.amount * pixelsPerAmount,
              );
            }
          }
          textPainter.dispose();
          var positions = _calculatePositions(
            categories: categories,
            itemHeights: itemHeights,
            categoriesTop: incomeLabelHeight,
          );

          if (constraints.hasBoundedHeight &&
              positions.height < constraints.maxHeight) {
            final extraHeight = constraints.maxHeight - positions.height;
            itemHeights.updateAll(
              (item, height) =>
                  height + extraHeight * item.amount / budget.totalExpenses,
            );
            positions = _calculatePositions(
              categories: categories,
              itemHeights: itemHeights,
              categoriesTop: incomeLabelHeight,
            );
          }

          return SingleChildScrollView(
            child: SizedBox(
              height: positions.height,
              child: CustomPaint(
                painter: _SankeyPainter(
                  layout: layout,
                  positions: positions,
                  incomeColor: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: .4,
                  ),
                ),
                child: _SankeyLabels(
                  layout: layout,
                  positions: positions,
                  totalIncome: totalIncome,
                  incomeLabelHeight: incomeLabelHeight,
                  labelStyle: labelStyle,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

sealed class _NodePosition {
  const _NodePosition({required this.top, required this.bottom});

  final double top;
  final double bottom;

  double get height => bottom - top;

  Color get color;
}

class _CategoryPosition extends _NodePosition {
  const _CategoryPosition({
    required this.category,
    required this.incomeOffset,
    required super.top,
    required super.bottom,
  });

  final ExpenseCategory category;
  final double incomeOffset;

  @override
  Color get color => category.color;
}

class _SubItemPosition extends _NodePosition {
  const _SubItemPosition({
    required this.category,
    required this.item,
    required super.top,
    required super.bottom,
  });

  final ExpenseCategory category;
  final ExpenseCategoryItem item;

  @override
  Color get color => category.color;
}

class _SankeyPositions {
  const _SankeyPositions({required this.categories, required this.subItems});

  final List<_CategoryPosition> categories;
  final List<_SubItemPosition> subItems;

  double get incomeTop =>
      (categories.first.top + categories.last.bottom - incomeHeight) / 2;
  double get incomeHeight =>
      categories.last.incomeOffset + categories.last.height;
  double get height =>
      math.max(subItems.last.bottom, categories.last.bottom) + 12;
}

_SankeyPositions _calculatePositions({
  required List<ExpenseCategory> categories,
  required Map<ExpenseCategoryItem, double> itemHeights,
  required double categoriesTop,
}) {
  final categoryPositions = <_CategoryPosition>[];
  final subPositions = <_SubItemPosition>[];
  var subY = 4.0;
  var categoryY = categoriesTop;
  var packedIncomeY = 0.0;

  for (final category in categories) {
    var categoryHeight = -_kSourceGap;

    for (final item in category.nonEmptyItems) {
      // Use the same visible thickness throughout each ribbon, including
      // the minimum height that keeps small expenses legible.
      final itemHeight = itemHeights[item]!;
      subPositions.add(
        _SubItemPosition(
          category: category,
          item: item,
          top: subY,
          bottom: subY + itemHeight,
        ),
      );
      categoryHeight += itemHeight + _kSourceGap;
      subY += itemHeight + _kItemGap;
    }

    // Categories stay tightly packed so their labels sit on nearly flat
    // ribbons; the fan-out happens between categories and items.
    categoryPositions.add(
      _CategoryPosition(
        category: category,
        incomeOffset: packedIncomeY,
        top: categoryY,
        bottom: categoryY + categoryHeight,
      ),
    );
    categoryY += categoryHeight + _kCategoryGap;
    packedIncomeY += categoryHeight + _kSourceGap;
    subY += _kItemGroupGap - _kItemGap;
  }

  return _SankeyPositions(
    categories: categoryPositions,
    subItems: subPositions,
  );
}

class _SankeyLayout {
  const _SankeyLayout({required this.width});

  final double width;

  double get incomeBlockX => _kHorizontalPadding;
  double get catBlockX => width * 0.34;
  double get catLabelX => incomeBlockX + _kBlockWidth + _kFlowInset;
  double get subBlockX => width * 0.52;
  double get subLabelX => subBlockX + _kBlockWidth + _kLabelPadding;
  double get subLabelWidth =>
      math.max(0, width - subLabelX - _kHorizontalPadding);
  double get amountMaxWidth => subLabelWidth * 0.6;
}

class _SankeyLabels extends StatelessWidget {
  const _SankeyLabels({
    required this.layout,
    required this.positions,
    required this.totalIncome,
    required this.incomeLabelHeight,
    required this.labelStyle,
  });

  final _SankeyLayout layout;
  final _SankeyPositions positions;
  final double totalIncome;
  final double incomeLabelHeight;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toString();
    final amountStyle = labelStyle.copyWith(fontWeight: FontWeight.w700);

    return Stack(
      children: [
        Positioned(
          left: layout.incomeBlockX,
          top: 0,
          height: incomeLabelHeight,
          width: layout.subBlockX - layout.incomeBlockX,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                text: '${context.tr(LocaleKeys.expenses_income)} ',
                style: labelStyle.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                children: [
                  TextSpan(
                    text: totalIncome.simpleCurrency(locale),
                    style: amountStyle,
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        for (final pos in positions.categories)
          Positioned(
            left: layout.catLabelX,
            width: layout.catBlockX - layout.catLabelX - _kLabelPadding,
            top: pos.top,
            height: pos.height,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(pos.category.name, style: amountStyle),
                  Text(
                    pos.category.total.simpleCurrency(locale),
                    style: labelStyle.copyWith(
                      color: labelStyle.color?.withValues(alpha: .7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        for (final pos in positions.subItems)
          Positioned(
            left: layout.subLabelX,
            top: pos.top,
            height: pos.height,
            width: layout.subLabelWidth,
            child: Row(
              spacing: _kAmountSpacing,
              children: [
                Expanded(child: Text(pos.item.name, style: labelStyle)),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: layout.amountMaxWidth),
                  child: Text(
                    pos.item.amount.simpleCurrency(locale),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: amountStyle,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SankeyPainter extends CustomPainter {
  _SankeyPainter({
    required this.layout,
    required this.positions,
    required this.incomeColor,
  });

  final _SankeyLayout layout;
  final _SankeyPositions positions;
  final Color incomeColor;

  @override
  void paint(Canvas canvas, Size size) {
    _drawFlowsToCategories(canvas);
    _drawFlowsToSubItems(canvas);

    _drawBlock(
      canvas,
      x: layout.incomeBlockX,
      top: positions.incomeTop,
      height: positions.incomeHeight,
      color: incomeColor,
    );
    _drawBlocks(canvas, positions.categories, x: layout.catBlockX);
    _drawBlocks(canvas, positions.subItems, x: layout.subBlockX);
  }

  void _drawBlocks(
    Canvas canvas,
    List<_NodePosition> nodes, {
    required double x,
  }) {
    for (final pos in nodes) {
      _drawBlock(
        canvas,
        x: x,
        top: pos.top,
        height: pos.height,
        color: pos.color,
      );
    }
  }

  void _drawFlowsToCategories(Canvas canvas) {
    for (final pos in positions.categories) {
      _drawGradientFlow(
        canvas,
        startBlockX: layout.incomeBlockX,
        startTop: positions.incomeTop + pos.incomeOffset,
        endBlockX: layout.catBlockX,
        endTop: pos.top,
        height: pos.height,
        startColor: pos.color.withValues(alpha: _kFlowEdgeOpacity),
        endColor: pos.color.withValues(alpha: _kFlowOpacity),
      );
    }
  }

  void _drawFlowsToSubItems(Canvas canvas) {
    for (final catPos in positions.categories) {
      final catSubItems = positions.subItems.where(
        (s) => s.category == catPos.category,
      );

      var catY = catPos.top;
      for (final subPos in catSubItems) {
        _drawGradientFlow(
          canvas,
          startBlockX: layout.catBlockX,
          startTop: catY,
          endBlockX: layout.subBlockX,
          endTop: subPos.top,
          height: subPos.height,
          startColor: subPos.color.withValues(alpha: _kFlowOpacity),
          endColor: subPos.color.withValues(alpha: _kFlowEdgeOpacity),
        );

        catY += subPos.height + _kSourceGap;
      }
    }
  }

  void _drawBlock(
    Canvas canvas, {
    required double x,
    required double top,
    required double height,
    required Color color,
  }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, top, _kBlockWidth, height),
        const Radius.circular(_kBlockRadius),
      ),
      Paint()..color = color,
    );
  }

  void _drawGradientFlow(
    Canvas canvas, {
    required double startBlockX,
    required double startTop,
    required double endBlockX,
    required double endTop,
    required double height,
    required Color startColor,
    required Color endColor,
  }) {
    final startX = startBlockX + _kBlockWidth + _kFlowInset;
    final endX = endBlockX - _kFlowInset;
    // Horizontal tangents keep both ends flush with their vertical nodes.
    final middleX = (startX + endX) / 2;
    final path = Path()
      ..moveTo(startX, startTop)
      ..cubicTo(middleX, startTop, middleX, endTop, endX, endTop)
      ..lineTo(endX, endTop + height)
      ..cubicTo(
        middleX,
        endTop + height,
        middleX,
        startTop + height,
        startX,
        startTop + height,
      )
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(Offset(startX, 0), Offset(endX, 0), [
          startColor,
          endColor,
        ]),
    );
  }

  @override
  bool shouldRepaint(covariant _SankeyPainter oldDelegate) => true;
}
