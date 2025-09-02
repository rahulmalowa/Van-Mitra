import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:forest_watch/widgets/mediaQuery.dart';

class FWButton extends StatelessWidget {
  final String text;
  final bool loading;
  final VoidCallback? onPressed;
   final TextStyle? textStyle; // <-- add this


  const FWButton({
    super.key,
    required this.text,
    this.loading = false,
    this.onPressed,
     this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:  EdgeInsets.only(top:context.ht*.02,left: context.wt*.01,right: context.wt*.01), // ✅ Correct usage
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Color.fromARGB(255, 52, 146, 58),
          foregroundColor: Colors.white,
         // padding:  EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(text,style: textStyle ?? const TextStyle(fontSize: 17),),
      ),
    );
  }
}

class FWTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType? type;
  final bool obscure;
  const FWTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.type,
    this.obscure = false,
    required TextInputType keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller, // value hold
      keyboardType: type, // email/phone, etc
      obscureText: obscure, // password hide
      decoration: InputDecoration(
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
