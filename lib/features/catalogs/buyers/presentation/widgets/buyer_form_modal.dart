import 'package:flutter/material.dart';

import '../../../../../app/theme/app_colors.dart';

/// Resultado devuelto por [BuyerFormModal] al guardar un comprador/destino.
class BuyerFormResult {
  final bool isNewRecord;
  final String code;
  final String name;
  final String phone;
  final String buyerType; // 'fundicion' | 'siderurgica' | 'cliente'
  final String zone;
  final String packagingPreference;
  final String notes;
  final bool isPriority;
  final bool isActive;

  const BuyerFormResult({
    required this.isNewRecord,
    required this.code,
    required this.name,
    required this.phone,
    required this.buyerType,
    required this.zone,
    required this.packagingPreference,
    required this.notes,
    required this.isPriority,
    required this.isActive,
  });
}

/// Ventana modal Kinetic Amber para registrar o editar un comprador (`buyers`).
/// Respeta estrictamente el alcance MVP v1.0:
/// - Comprador = cliente o fundición destino de entregas limpias (`0%` merma, sin QR)
/// - 100% offline (avatar de iniciales locales, cero imágenes remotas)
/// - Sin roles internos, supervisores, turnos ni cajas múltiples
/// - Borrado lógico mediante estado `is_active`
class BuyerFormModal extends StatefulWidget {
  final bool isEdit;
  final String initialCode;
  final String initialName;
  final String initialPhone;
  final String initialBuyerType;
  final String initialZone;
  final String initialPackaging;
  final String initialNotes;
  final bool initialIsPriority;
  final bool initialIsActive;
  final String suggestedNewCode;
  final Future<void> Function(BuyerFormResult result) onSave;

  const BuyerFormModal({
    super.key,
    required this.isEdit,
    required this.initialCode,
    required this.initialName,
    required this.initialPhone,
    required this.initialBuyerType,
    required this.initialZone,
    required this.initialPackaging,
    required this.initialNotes,
    required this.initialIsPriority,
    required this.initialIsActive,
    required this.suggestedNewCode,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required bool isEdit,
    required String initialCode,
    required String initialName,
    required String initialPhone,
    required String initialBuyerType,
    required String initialZone,
    required String initialPackaging,
    required String initialNotes,
    required bool initialIsPriority,
    required bool initialIsActive,
    required String suggestedNewCode,
    required Future<void> Function(BuyerFormResult result) onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.brandDarkSurface.withValues(alpha: 0.45),
      builder: (_) => BuyerFormModal(
        isEdit: isEdit,
        initialCode: initialCode,
        initialName: initialName,
        initialPhone: initialPhone,
        initialBuyerType: initialBuyerType,
        initialZone: initialZone,
        initialPackaging: initialPackaging,
        initialNotes: initialNotes,
        initialIsPriority: initialIsPriority,
        initialIsActive: initialIsActive,
        suggestedNewCode: suggestedNewCode,
        onSave: onSave,
      ),
    );
  }

  @override
  State<BuyerFormModal> createState() => _BuyerFormModalState();
}

class _BuyerFormModalState extends State<BuyerFormModal> {
  static const List<String> _zones = [
    'Zona Industrial Norte',
    'Parque Industrial',
    'Zona Centro',
    'Zona Sur',
    'Planta Local',
  ];

  late bool _isEditMode;
  late TextEditingController _nameCtrl;
  late TextEditingController _codeCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _notesCtrl;

  late String _buyerType; // 'fundicion' | 'siderurgica' | 'cliente'
  late String _selectedZone;
  late String _packaging; // 'Costal / Paca' | 'Tambor / Cubo' | 'Paca / Atado'
  late bool _isPriority;
  late bool _isActive;

  bool _isSaving = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.isEdit;
    _nameCtrl = TextEditingController(text: widget.initialName);
    _codeCtrl = TextEditingController(text: widget.initialCode);
    _phoneCtrl = TextEditingController(text: widget.initialPhone);
    _notesCtrl = TextEditingController(text: widget.initialNotes);

    _buyerType = _normalizeBuyerType(widget.initialBuyerType);
    _selectedZone = _normalizeZone(widget.initialZone);
    _packaging = _normalizePackaging(widget.initialPackaging);
    _isPriority = widget.initialIsPriority;
    _isActive = widget.initialIsActive;

    _nameCtrl.addListener(_refreshPreview);
    _codeCtrl.addListener(_refreshPreview);
  }

  void _refreshPreview() {
    if (mounted) setState(() {});
  }

  String _normalizeBuyerType(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('sider')) return 'siderurgica';
    if (lower.contains('cliente')) return 'cliente';
    return 'fundicion';
  }

  String _normalizeZone(String raw) {
    final trimmed = raw.trim();
    for (final z in _zones) {
      if (z.toLowerCase() == trimmed.toLowerCase()) return z;
    }
    return _zones.first;
  }

  String _normalizePackaging(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('tambor') || lower.contains('cubo')) {
      return 'Tambor / Cubo';
    }
    if (lower.contains('atado')) {
      return 'Paca / Atado';
    }
    return 'Costal / Paca';
  }

  String _buyerTypeLabel(String type) {
    switch (type) {
      case 'siderurgica':
        return 'Siderúrgica';
      case 'cliente':
        return 'Cliente Directo';
      case 'fundicion':
      default:
        return 'Fundición Industrial';
    }
  }

  String _computeInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CM';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  void _switchMode(bool toEdit) {
    if (_isEditMode == toEdit) return;
    if (toEdit && !widget.isEdit) return;

    setState(() {
      _isEditMode = toEdit;
      _validationError = null;
      if (!toEdit) {
        _nameCtrl.clear();
        _codeCtrl.text = widget.suggestedNewCode;
        _phoneCtrl.clear();
        _notesCtrl.clear();
        _buyerType = 'fundicion';
        _selectedZone = _zones.first;
        _packaging = 'Costal / Paca';
        _isPriority = false;
        _isActive = true;
      } else {
        _nameCtrl.text = widget.initialName;
        _codeCtrl.text = widget.initialCode;
        _phoneCtrl.text = widget.initialPhone;
        _notesCtrl.text = widget.initialNotes;
        _buyerType = _normalizeBuyerType(widget.initialBuyerType);
        _selectedZone = _normalizeZone(widget.initialZone);
        _packaging = _normalizePackaging(widget.initialPackaging);
        _isPriority = widget.initialIsPriority;
        _isActive = widget.initialIsActive;
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.removeListener(_refreshPreview);
    _codeCtrl.removeListener(_refreshPreview);
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;

    final cleanName = _nameCtrl.text.trim();
    if (cleanName.isEmpty) {
      setState(
        () => _validationError =
            'Ingresa el nombre o razón social del comprador/fundición.',
      );
      return;
    }

    setState(() {
      _validationError = null;
      _isSaving = true;
    });

    final cleanCode = _codeCtrl.text.trim().isEmpty
        ? widget.suggestedNewCode
        : _codeCtrl.text.trim().toUpperCase();

    try {
      await widget.onSave(
        BuyerFormResult(
          isNewRecord: !_isEditMode,
          code: cleanCode,
          name: cleanName,
          phone: _phoneCtrl.text.trim(),
          buyerType: _buyerType,
          zone: _selectedZone,
          packagingPreference: _packaging,
          notes: _notesCtrl.text.trim(),
          isPriority: _isPriority,
          isActive: _isActive,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _validationError =
              'No se pudo guardar el comprador. Intenta nuevamente.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.90;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, bottomInset + 12),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfacePure,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderWarm, width: 1),
            boxShadow: const [AppShadows.cardDark],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Top Grab Handle ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: Container(
                  width: 40,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.borderWarm,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),

              // ── Modal Header ──────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.borderWarm.withValues(alpha: 0.70),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _isEditMode
                                      ? 'Editar Comprador'
                                      : 'Registrar Comprador',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandDarkSurface,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Selector tipo pill Modo (Edición | Nuevo)
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: AppColors.brandYellowLight,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.brandYellow
                                        .withValues(alpha: 0.40),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildModePill(
                                      label: 'Edición',
                                      selected: _isEditMode,
                                      enabled: widget.isEdit,
                                      onTap: () => _switchMode(true),
                                    ),
                                    _buildModePill(
                                      label: 'Nuevo',
                                      selected: !_isEditMode,
                                      enabled: true,
                                      onTap: () => _switchMode(false),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Clientes y destinos de fundición para entregas',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brandMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.scaffoldBackground,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderWarm),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.brandDarkSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Contenido Scrollable ──────────────────────────────────────
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero / Profile Summary Card (Navy #1D2B4F con barra dorada)
                      _buildProfileSummaryCard(),
                      const SizedBox(height: 12),

                      if (_validationError != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.errorBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.30),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                size: 17,
                                color: AppColors.error,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _validationError!,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // 1. Datos del Comprador y Destino
                      _buildSectionCard(
                        icon: Icons.badge_rounded,
                        title: '1. DATOS DEL COMPRADOR Y DESTINO',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('TIPO DE DESTINO'),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTypeChip(
                                    keyId: 'fundicion',
                                    label: 'Fundición',
                                    icon: Icons.factory_rounded,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildTypeChip(
                                    keyId: 'siderurgica',
                                    label: 'Siderúrgica',
                                    icon: Icons.precision_manufacturing_rounded,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildTypeChip(
                                    keyId: 'cliente',
                                    label: 'Cliente',
                                    icon: Icons.storefront_rounded,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            _buildFieldLabel('NOMBRE O RAZÓN SOCIAL'),
                            const SizedBox(height: 4),
                            _buildIconInput(
                              controller: _nameCtrl,
                              hint: 'Ej. Fundición Industrial del Norte',
                              icon: Icons.business_rounded,
                              iconColor: AppColors.brandMuted,
                            ),
                            const SizedBox(height: 10),

                            // Folio / Clave & Teléfono
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildFieldLabel('FOLIO / CLAVE'),
                                      const SizedBox(height: 4),
                                      _buildIconInput(
                                        controller: _codeCtrl,
                                        hint: 'COMP-001',
                                        icon: Icons.fingerprint_rounded,
                                        iconColor: AppColors.brandMuted,
                                        isBold: true,
                                        textCapitalization:
                                            TextCapitalization.characters,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildFieldLabel('TELÉFONO CONTACTO'),
                                      const SizedBox(height: 4),
                                      _buildIconInput(
                                        controller: _phoneCtrl,
                                        hint: '81 9000 1100',
                                        icon: Icons.call_rounded,
                                        iconColor: AppColors.success,
                                        keyboardType: TextInputType.phone,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Zona / Ubicación Habitual
                            _buildFieldLabel('ZONA / UBICACIÓN DE DESCARGA'),
                            const SizedBox(height: 4),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: AppColors.surfacePure,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.borderWarm,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    size: 17,
                                    color: AppColors.brandYellow,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _selectedZone,
                                        isExpanded: true,
                                        icon: const Icon(
                                          Icons.expand_more_rounded,
                                          size: 18,
                                          color: AppColors.brandMuted,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.brandDarkSurface,
                                        ),
                                        items: _zones
                                            .map(
                                              (z) => DropdownMenuItem<String>(
                                                value: z,
                                                child: Text(z),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (v) {
                                          if (v != null) {
                                            setState(() => _selectedZone = v);
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Empaque Habitual de Entrega (3 tarjetas estilo Turno)
                            _buildFieldLabel('EMPAQUE HABITUAL DE ENTREGA'),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildPackagingCard(
                                    value: 'Costal / Paca',
                                    title: 'Costal / Paca',
                                    subtitle: 'SACK • BALE',
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildPackagingCard(
                                    value: 'Tambor / Cubo',
                                    title: 'Tambor / Cubo',
                                    subtitle: 'DRUM • CUBE',
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildPackagingCard(
                                    value: 'Paca / Atado',
                                    title: 'Paca / Atado',
                                    subtitle: 'BALE limpio',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 2. Condiciones de Entrega y Estado
                      _buildSectionCard(
                        icon: Icons.local_shipping_rounded,
                        title: '2. ENTREGA Y ESTADO',
                        trailingBadge: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0xFFFCD34D)),
                          ),
                          child: const Text(
                            '0% Merma • Sin QR',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF78350F),
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('NOTAS DE RECEPCIÓN (OPCIONAL)'),
                            const SizedBox(height: 4),
                            _buildIconInput(
                              controller: _notesCtrl,
                              hint:
                                  'Ej. Horarios de descarga, requisitos de empaque limpio...',
                              icon: Icons.notes_rounded,
                              iconColor: AppColors.brandMuted,
                              maxLines: 2,
                            ),
                            const SizedBox(height: 10),

                            // Switch 1: Destino Prioritario
                            _buildSwitchTile(
                              icon: Icons.star_rounded,
                              iconBg: AppColors.brandYellowLight,
                              iconColor: AppColors.brandYellowDeep,
                              title: 'Destino Prioritario',
                              titleColor: AppColors.brandDarkSurface,
                              subtitle:
                                  'Acceso rápido al registrar cortes de entrega',
                              value: _isPriority,
                              activeTrackColor: AppColors.brandYellow,
                              onChanged: (v) =>
                                  setState(() => _isPriority = v),
                            ),
                            const SizedBox(height: 8),

                            // Switch 2: Estado Activo en Catálogo (`is_active`)
                            _buildSwitchTile(
                              icon: Icons.check_circle_rounded,
                              iconBg: _isActive
                                  ? const Color(0xFFECFDF5)
                                  : const Color(0xFFF1F5F9),
                              iconColor: _isActive
                                  ? AppColors.success
                                  : AppColors.brandMuted,
                              title: _isActive
                                  ? 'Estado: Activo en Catálogo'
                                  : 'Estado: Inactivo (Borrado Lógico)',
                              titleColor: _isActive
                                  ? const Color(0xFF047857)
                                  : AppColors.brandMuted,
                              showStatusDot: true,
                              subtitle:
                                  'Disponible en cortes de entrega a fundición',
                              value: _isActive,
                              activeTrackColor: const Color(0xFF10B981),
                              onChanged: (v) => setState(() => _isActive = v),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Botones de Acción Fijos en el Pie ─────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                decoration: BoxDecoration(
                  color: AppColors.surfacePure,
                  border: Border(
                    top: BorderSide(
                      color: AppColors.borderWarm.withValues(alpha: 0.70),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    // Cancelar (1/3)
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.surfacePure,
                          foregroundColor: AppColors.brandDarkSurface,
                          side: const BorderSide(color: AppColors.borderWarm),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text(
                          'Cancelar',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Guardar Cambios en Ámbar Dorado (2/3)
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandYellow,
                          foregroundColor: AppColors.brandDarkSurface,
                          elevation: 2,
                          shadowColor:
                              AppColors.brandYellow.withValues(alpha: 0.45),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: AppColors.brandYellowDeep
                                  .withValues(alpha: 0.30),
                            ),
                          ),
                        ),
                        onPressed: _isSaving ? null : _handleSave,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isSaving)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.brandDarkSurface,
                                ),
                              )
                            else
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: AppColors.brandDarkSurface,
                              ),
                            const SizedBox(width: 6),
                            Text(
                              _isSaving
                                  ? 'Guardando...'
                                  : (_isEditMode
                                      ? 'Guardar Cambios'
                                      : 'Registrar Comprador'),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandDarkSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Hero / Profile Summary Card (Navy #1D2B4F con barra dorada inferior) ──
  Widget _buildProfileSummaryCard() {
    final displayName = _nameCtrl.text.trim().isEmpty
        ? 'Nuevo Comprador / Destino'
        : _nameCtrl.text.trim();
    final displayCode = _codeCtrl.text.trim().isEmpty
        ? widget.suggestedNewCode
        : _codeCtrl.text.trim().toUpperCase();
    final initials = _computeInitials(displayName);
    final subtitle = '${_buyerTypeLabel(_buyerType)} • $_selectedZone';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.brandDark,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppShadows.cardDark],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.brandYellow.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    // Avatar de iniciales locales (100% offline)
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.brandDarkSurface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.brandYellow,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                initials,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandYellow,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: AppColors.brandYellow,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.brandDark,
                                  width: 1.5,
                                ),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.edit_rounded,
                                  size: 12,
                                  color: AppColors.brandDarkSurface,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  displayCode,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandYellow,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: _isActive
                                      ? const Color(0xFF34D399)
                                      : const Color(0xFFFBBF24),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isActive ? 'Activo' : 'Inactivo',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: _isActive
                                      ? const Color(0xFF34D399)
                                      : const Color(0xFFFBBF24),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // Highlight Gold Bar inferior (Condición de Entrega MVP)
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.12),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_shipping_rounded,
                            size: 16,
                            color: AppColors.brandYellow,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Entrega Limpia',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                        ],
                      ),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandYellow.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color:
                                  AppColors.brandYellow.withValues(alpha: 0.30),
                            ),
                          ),
                          child: Text(
                            '$_packaging • 0% merma',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandYellow,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModePill({
    required String label,
    required bool selected,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandYellow : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
            color: selected
                ? AppColors.brandDarkSurface
                : (enabled
                    ? AppColors.brandMuted
                    : AppColors.brandMuted.withValues(alpha: 0.45)),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    Widget? trailingBadge,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderWarm, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.brandYellow),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkSurface,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              if (trailingBadge != null) ...[
                const SizedBox(width: 6),
                trailingBadge,
              ],
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColors.brandMuted,
        letterSpacing: 0.4,
      ),
    );
  }

  Widget _buildIconInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color iconColor,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool isBold = false,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      style: TextStyle(
        fontSize: 12,
        fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
        color: AppColors.brandDarkSurface,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.surfacePure,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        prefixIcon: Icon(icon, size: 16, color: iconColor),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 34,
          minHeight: 34,
        ),
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: AppColors.brandMuted.withValues(alpha: 0.65),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderWarm, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.brandYellow, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildTypeChip({
    required String keyId,
    required String label,
    required IconData icon,
  }) {
    final selected = _buyerType == keyId;
    return GestureDetector(
      onTap: () => setState(() => _buyerType = keyId),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandYellow : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.brandYellowDeep.withValues(alpha: 0.30)
                : AppColors.borderWarm,
          ),
          boxShadow: selected ? const [AppShadows.soft] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? AppColors.brandDarkSurface
                  : AppColors.brandMuted,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected
                      ? AppColors.brandDarkSurface
                      : AppColors.brandMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackagingCard({
    required String value,
    required String title,
    required String subtitle,
  }) {
    final selected = _packaging == value;
    return GestureDetector(
      onTap: () => setState(() => _packaging = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandYellowLight : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.brandYellow : AppColors.borderWarm,
            width: selected ? 1.3 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                color: selected
                    ? AppColors.brandYellowDeep
                    : AppColors.brandMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w500,
                color: AppColors.brandMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required Color titleColor,
    bool showStatusDot = false,
    required String subtitle,
    required bool value,
    required Color activeTrackColor,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Icon(icon, size: 18, color: iconColor),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (showStatusDot) ...[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: value
                              ? const Color(0xFF10B981)
                              : AppColors.brandMuted,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.brandMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => onChanged(!value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 44,
              height: 24,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: value ? activeTrackColor : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 180),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: value ? AppColors.brandDarkSurface : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: const [AppShadows.soft],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
