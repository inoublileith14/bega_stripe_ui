import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BegaCardInput extends ConsumerStatefulWidget {
  final ValueChanged<CardDetails>? onCardChanged;
  final String? placeholder;
  final bool autofocus;
  final TextStyle? style;
  final InputDecoration? decoration;
  final EdgeInsetsGeometry? contentPadding;

  const BegaCardInput({
    Key? key,
    this.onCardChanged,
    this.placeholder,
    this.autofocus = false,
    this.style,
    this.decoration,
    this.contentPadding,
  }) : super(key: key);

  @override
  ConsumerState<BegaCardInput> createState() => _BegaCardInputState();
}

class _BegaCardInputState extends ConsumerState<BegaCardInput> {
  CardDetails? _cardDetails;
  
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: widget.decoration != null
          ? null
          : BoxDecoration(
              border: Border.all(
                color: Theme.of(context).dividerColor,
                width: 1.0,
              ),
              borderRadius: BorderRadius.circular(8.0),
            ),
      child: Padding(
        padding: widget.contentPadding ?? 
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: CardField(
          onCardChanged: (card) {
            setState(() {
              _cardDetails = card;
            });
            widget.onCardChanged?.call(card);
          },
          style: CardFieldInputDetails(
            fontSize: widget.style?.fontSize ?? 16.0,
            textColor: widget.style?.color ?? Theme.of(context).textTheme.bodyLarge?.color,
            placeholderColor: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
          ),
          decoration: CardFieldInputDecoration(
            border: const OutlineInputBorder(
              borderSide: BorderSide.none,
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide.none,
            ),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide.none,
            ),
          ),
          autofocus: widget.autofocus,
        ),
      ),
    );
  }

  CardDetails? get cardDetails => _cardDetails;
  
  bool get isComplete => _cardDetails?.complete == true;
  
  bool get isValid => _cardDetails?.validNumber == true &&
                     _cardDetails?.validExpiryDate == true &&
                     _cardDetails?.validCVC == true;
}