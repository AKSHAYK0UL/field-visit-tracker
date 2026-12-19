import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/adaptive_loading_indicator.dart';
import '../../domain/entities/visit.dart';
import '../bloc/visit_bloc.dart';
import '../bloc/visit_event.dart';
import '../bloc/visit_state.dart';
import '../shared/visit_outcome_selector.dart';

class EditVisitScreen extends StatefulWidget {
  const EditVisitScreen({super.key, required this.visit});
  final Visit visit;

  @override
  State<EditVisitScreen> createState() => _EditVisitScreenState();
}

class _EditVisitScreenState extends State<EditVisitScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _shopNameController;
  late final TextEditingController _noteController;
  late VisitOutcome _selectedOutcome;

  @override
  void initState() {
    super.initState();
    _shopNameController = TextEditingController(text: widget.visit.shopName);
    _noteController = TextEditingController(text: widget.visit.note ?? '');
    _selectedOutcome = widget.visit.outcome;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<VisitBloc>().add(const VisitMessagesCleared());
    });
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VisitBloc, VisitState>(
      listenWhen: (previous, current) =>
          previous.saveCompleted != current.saveCompleted ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.saveCompleted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(content: Text('Visit updated.')),
            );
          context.pop();
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit visit')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              children: [
                Text('Update visit details', style: AppTextStyles.heading),
                const SizedBox(height: 28),
                _FieldLabel('Shop name', required: true),
                TextFormField(
                  controller: _shopNameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Enter shop name',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Shop name is required'
                          : null,
                ),
                const SizedBox(height: 22),
                _FieldLabel('Visit outcome', required: true),
                VisitOutcomeSelector(
                  value: _selectedOutcome,
                  onChanged: (value) =>
                      setState(() => _selectedOutcome = value ?? _selectedOutcome),
                  validator: (value) => value == null ? 'Select an outcome' : null,
                ),
                const SizedBox(height: 22),
                _FieldLabel('Note'),
                TextFormField(
                  controller: _noteController,
                  minLines: 3,
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Add any useful details (optional)',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 30),
                BlocBuilder<VisitBloc, VisitState>(
                  buildWhen: (p, c) => p.isSaving != c.isSaving,
                  builder: (context, state) => FilledButton.icon(
                    onPressed: state.isSaving ? null : _saveVisit,
                    icon: state.isSaving
                        ? const AdaptiveLoadingIndicator(size: 18)
                        : const Icon(Icons.save_outlined),
                    label: Text(state.isSaving ? 'Saving…' : 'Save changes'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _saveVisit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<VisitBloc>().add(
          UpdateVisitRequested(
            id: widget.visit.id,
            shopName: _shopNameController.text.trim(),
            outcome: _selectedOutcome,
            note: _noteController.text.trim(),
          ),
        );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label, {this.required = false});
  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(label, style: AppTextStyles.bodyEmphasis),
          if (required) ...[
            const SizedBox(width: 3),
            Text('*',
                style: AppTextStyles.bodyEmphasis
                    .copyWith(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
    );
  }
}
