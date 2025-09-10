import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BegaCardInput extends ConsumerStatefulWidget {
  final ValueChanged<CardFieldInputDetails>? onCardChanged;
  final ValueChanged<String?>? onValidationChanged;
  final String? placeholder;
  final bool autofocus;
  final TextStyle? style;
  final InputDecoration? decoration;
  final EdgeInsetsGeometry? contentPadding;
  final bool showValidationErrors;

  const BegaCardInput({
    Key? key,
    this.onCardChanged,
    this.onValidationChanged,
    this.placeholder,
    this.autofocus = false,
    this.style,
    this.decoration,
    this.contentPadding,
    this.showValidationErrors = true,
  }) : super(key: key);

  @override
  ConsumerState<BegaCardInput> createState() => _BegaCardInputState();
}

class _BegaCardInputState extends ConsumerState<BegaCardInput> {
  CardFieldInputDetails? _cardDetails;
  String? _validationError;

  void _validateCard(CardFieldInputDetails? card) {
    String? error;
    
    if (card != null && card.complete) {
      // Basic validation - in a real implementation you'd use proper Stripe validation
      error = null; // Simplified for now
    }
    
    if (_validationError != error) {
      setState(() {
        _validationError = error;
      });
      widget.onValidationChanged?.call(error);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final hasError = _validationError != null && widget.showValidationErrors;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: widget.decoration != null
              ? null
              : BoxDecoration(
                  border: Border.all(
                    color: hasError 
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).dividerColor,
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
                _validateCard(card);
                if (card != null) {
                  widget.onCardChanged?.call(card);
                }
              },
              autofocus: widget.autofocus,
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 8.0, left: 12.0),
            child: Text(
              _validationError!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12.0,
              ),
            ),
          ),
      ],
    );
  }

  CardFieldInputDetails? get cardDetails => _cardDetails;
  
  bool get isComplete => _cardDetails?.complete == true;
  
  String? get validationError => _validationError;
  
  bool get hasError => _validationError != null;
  
  void clearValidation() {
    if (_validationError != null) {
      setState(() {
        _validationError = null;
      });
      widget.onValidationChanged?.call(null);
    }
  }
}