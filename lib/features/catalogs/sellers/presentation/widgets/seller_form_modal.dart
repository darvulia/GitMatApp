import 'package:flutter/material.dart';

import '../../../../../app/theme/app_colors.dart';

/// Resultado devuelto por [SellerFormModal] al guardar un vendedor.
class SellerFormResult {
  final bool isNewRecord;
  final String code;
  final String name;
  final String phone;
  final String sellerType; // 'recolector' | 'empresa' | 'particular'
  final String zone;
  final String primaryMaterial;
  final String tariffLabel;
  final String preferredPayment; // 'CASH' | 'SPEI_TRANSFER'
  final bool isFrequent;
  final String notes;

  const SellerFormResult({
    required this.isNewRecord,
    required this.code,
    required this.name,
    required this.phone,
    required this.sellerType,
    required this.zone,
    required this.primaryMaterial,
    required this.tariffLabel,
    required this.preferredPayment,
    required this.isFrequent,
    required this.notes,
  });
}

/// Ventana modal Kinetic Amber para registrar o editar un vendedor.
/// Respeta estrictamente el alcance MVP v1.0:
/// - 100% offline (avatar de iniciales locales, cero imágenes remotas)
/// - Pago inmediato exclusivamente (`CASH` o `SPEI_TRANSFER`, sin crédito)
/// - Sin campos fiscales (RFC) fuera del alcance MVP
class SellerFormModal extends StatefulWidget {
  final bool isEdit;
  final String initialCode;
  final String initialName;
  final String initialPhone;
  final String initialSellerType;
  final String initialZone;
  final String initialPrimaryMaterial;
  final String initialTariffLabel;
  final String initialPreferredPayment;
  final bool initialIsFrequent;
  final bool initialIsActive;
  final String initialNotes;
  final String suggestedNewCode;
  final Future<void> Function(SellerFormResult result) onSave;

  const SellerFormModal({
    super.key,
    required this.isEdit,
    required this.initialCode,
    required this.initialName,
    required this.initialPhone,
    required this.initialSellerType,
    required this.initialZone,
    required this.initialPrimaryMaterial,
    required this.initialTariffLabel,
    required this.initialPreferredPayment,
    required this.initialIsFrequent,
    required this.initialIsActive,
    required this.initialNotes,
    required this.suggestedNewCode,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required bool isEdit,
    required String initialCode,
    required String initialName,
    required String initialPhone,
    required String initialSellerType,
    required String initialZone,
    required String initialPrimaryMaterial,
    required String initialTariffLabel,
    required String initialPreferredPayment,
    required bool initialIsFrequent,
    required bool initialIsActive,
    required String initialNotes,
    required String suggestedNewCode,
    required Future<void> Function(SellerFormResult result) onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.brandDarkSurface.withValues(alpha: 0.45),
      builder: (_) => SellerFormModal(
        isEdit: isEdit,
        initialCode: initialCode,
        initialName: initialName,
        initialPhone: initialPhone,
        initialSellerType: initialSellerType,
        initialZone: initialZone,
        initialPrimaryMaterial: initialPrimaryMaterial,
        initialTariffLabel: initialTariffLabel,
        initialPreferredPayment: initialPreferredPayment,
        initialIsFrequent: initialIsFrequent,
        initialIsActive: initialIsActive,
        initialNotes: initialNotes,
        suggestedNewCode: suggestedNewCode,
        onSave: onSave,
      ),
    );
  }

  @override
  State<SellerFormModal> createState() => _SellerFormModalState();
}

class _SellerFormModalState extends State<SellerFormModal> {
  static const List<String> _zones = [
    'Zona Norte',
    'Zona Centro',
    'Zona Sur',
    'Parque Industrial',
    'Zona Patio',
  ];

  static const List<_MaterialOption> _materialOptions = [
    _MaterialOption(label: 'Cobre / Bronce', icon: Icons.bolt_rounded),
    _MaterialOption(label: 'Aluminio', icon: Icons.view_in_ar_rounded),
    _MaterialOption(label: 'Chatarra Ferrosa', icon: Icons.hardware_rounded),
    _MaterialOption(label: 'Mixto / Otros', icon: Icons.category_rounded),
  ];

  late bool _isEditMode;
  late TextEditingController _nameCtrl;
  late TextEditingController _codeCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _notesCtrl;

  late String _sellerType; // 'recolector' | 'empresa' | 'particular'
  late String _selectedZone;
  late String _primaryMaterial;
  late String _tariffKey; // 'estandar' | 'preferencial' | 'mayorista'
  late String _preferredPayment; // 'CASH' | 'SPEI_TRANSFER'
  late bool _isFrequent;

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

    _sellerType = _normalizeSellerType(widget.initialSellerType);
    _selectedZone = _normalizeZone(widget.initialZone);
    _primaryMaterial = _normalizeMaterial(widget.initialPrimaryMaterial);
    _tariffKey = _normalizeTariffKey(widget.initialTariffLabel);
    _preferredPayment =
        widget.initialPreferredPayment == 'SPEI_TRANSFER'
            ? 'SPEI_TRANSFER'
            : 'CASH';
    _isFrequent = widget.initialIsFrequent;

    _nameCtrl.addListener(_refreshPreview);
    _codeCtrl.addListener(_refreshPreview);
  }

  void _refreshPreview() {
    if (mounted) setState(() {});
  }

  String _normalizeSellerType(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('empresa')) return 'empresa';
    if (lower.contains('particular')) return 'particular';
    return 'recolector';
  }

  String _normalizeZone(String raw) {
    final trimmed = raw.trim();
    for (final z in _zones) {
      if (z.toLowerCase() == trimmed.toLowerCase()) return z;
    }
    return _zones.first;
  }

  String _normalizeMaterial(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('aluminio')) return 'Aluminio';
    if (lower.contains('acero') || lower.contains('ferros') || lower.contains('chatarra')) {
      return 'Chatarra Ferrosa';
    }
    if (lower.contains('cobre') || lower.contains('bronce')) {
      return 'Cobre / Bronce';
    }
    return 'Mixto / Otros';
  }

  String _normalizeTariffKey(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('preferencial')) return 'preferencial';
    if (lower.contains('mayorista')) return 'mayorista';
    return 'estandar';
  }

  String _tariffDisplayLabel(String key) {
    switch (key) {
      case 'preferencial':
        return 'Preferencial (+2%)';
      case 'mayorista':
        return 'Mayorista (+5%)';
      case 'estandar':
      default:
        return 'Tarifa Estándar (Día)';
    }
  }

  String _sellerTypeDisplay(String type) {
    switch (type) {
      case 'empresa':
        return 'Empresa Proveedora';
      case 'particular':
        return 'Vendedor Particular';
      case 'recolector':
      default:
        return 'Recolector Independiente';
    }
  }

  String _computeInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'VN';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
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
        _sellerType = 'recolector';
        _selectedZone = _zones.first;
        _primaryMaterial = 'Cobre / Bronce';
        _tariffKey = 'estandar';
        _preferredPayment = 'CASH';
        _isFrequent = false;
      } else {
        _nameCtrl.text = widget.initialName;
        _codeCtrl.text = widget.initialCode;
        _phoneCtrl.text = widget.initialPhone;
        _notesCtrl.text = widget.initialNotes;
        _sellerType = _normalizeSellerType(widget.initialSellerType);
        _selectedZone = _normalizeZone(widget.initialZone);
        _primaryMaterial = _normalizeMaterial(widget.initialPrimaryMaterial);
        _tariffKey = _normalizeTariffKey(widget.initialTariffLabel);
        _preferredPayment =
            widget.initialPreferredPayment == 'SPEI_TRANSFER'
                ? 'SPEI_TRANSFER'
                : 'CASH';
        _isFrequent = widget.initialIsFrequent;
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
      setState(() => _validationError = 'Ingresa el nombre completo o razón social del vendedor.');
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
        SellerFormResult(
          isNewRecord: !_isEditMode,
          code: cleanCode,
          name: cleanName,
          phone: _phoneCtrl.text.trim(),
          sellerType: _sellerType,
          zone: _selectedZone,
          primaryMaterial: _primaryMaterial,
          tariffLabel: _tariffDisplayLabel(_tariffKey),
          preferredPayment: _preferredPayment,
          isFrequent: _isFrequent,
          notes: _notesCtrl.text.trim(),
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _validationError = 'No se pudo guardar el vendedor. Intenta nuevamente.';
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
                                      ? 'Editar Vendedor'
                                      : 'Registrar Vendedor',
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
                            'Directorio de Proveedores y Recolectores',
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
                      // Hero / Profile Summary Card (Navy #1D2B4F)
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

                      // 1. Tipo y Datos Generales
                      _buildSectionCard(
                        icon: Icons.person_rounded,
                        title: '1. TIPO Y DATOS GENERALES',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('CLASIFICACIÓN DE VENDEDOR'),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTypeChip(
                                    keyId: 'recolector',
                                    label: 'Recolector',
                                    icon: Icons.recycling_rounded,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildTypeChip(
                                    keyId: 'empresa',
                                    label: 'Empresa',
                                    icon: Icons.apartment_rounded,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildTypeChip(
                                    keyId: 'particular',
                                    label: 'Particular',
                                    icon: Icons.badge_rounded,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            _buildFieldLabel('NOMBRE COMPLETO O RAZÓN SOCIAL'),
                            const SizedBox(height: 4),
                            _buildIconInput(
                              controller: _nameCtrl,
                              hint: 'Ej. Carlos Mendoza Ruiz',
                              icon: Icons.badge_rounded,
                              iconColor: AppColors.brandMuted,
                            ),
                            const SizedBox(height: 10),

                            // Grid 2 columnas: Folio / Clave y Teléfono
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
                                        hint: 'VEND-015',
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
                                        hint: '81 4321 8765',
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
                            _buildFieldLabel('ZONA / UBICACIÓN HABITUAL'),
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
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 2. Condiciones Comerciales y Material
                      _buildSectionCard(
                        icon: Icons.payments_rounded,
                        title: '2. CONDICIONES COMERCIALES',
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
                            'Tarifa Activa',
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
                            // Material Principal (grid 2x2)
                            _buildFieldLabel('MATERIAL PRINCIPAL'),
                            const SizedBox(height: 6),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                              childAspectRatio: 3.6,
                              children: _materialOptions
                                  .map((opt) => _buildMaterialChip(opt))
                                  .toList(),
                            ),
                            const SizedBox(height: 10),

                            // Tarifa Pactada Sobre Catálogo (3 columnas)
                            _buildFieldLabel('TARIFA PACTADA SOBRE CATÁLOGO'),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildRateCard(
                                    keyId: 'estandar',
                                    title: 'Estándar',
                                    subtitle: '0% Base',
                                    highlightTrend: false,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildRateCard(
                                    keyId: 'preferencial',
                                    title: 'Preferencial',
                                    subtitle: '+2%',
                                    highlightTrend: true,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _buildRateCard(
                                    keyId: 'mayorista',
                                    title: 'Mayorista',
                                    subtitle: '+5% Vol',
                                    highlightTrend: false,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Método de Pago Habitual (solo CASH o SPEI_TRANSFER — regla MVP immediate)
                            _buildFieldLabel('MÉTODO DE PAGO HABITUAL'),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildPaymentButton(
                                    methodKey: 'CASH',
                                    label: 'Efectivo / Caja',
                                    icon: Icons.payments_rounded,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildPaymentButton(
                                    methodKey: 'SPEI_TRANSFER',
                                    label: 'Transferencia SPEI',
                                    icon: Icons.account_balance_rounded,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Switch Interactivo: Vendedor Frecuente / Prioritario
                            Container(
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
                                      color: AppColors.brandYellowLight,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.star_rounded,
                                        size: 18,
                                        color: AppColors.brandYellowDeep,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Vendedor Frecuente / Prioritario',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.brandDarkSurface,
                                          ),
                                        ),
                                        Text(
                                          'Acceso rápido y prioridad en báscula',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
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
                                    onTap: () => setState(
                                      () => _isFrequent = !_isFrequent,
                                    ),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      width: 44,
                                      height: 24,
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: _isFrequent
                                            ? AppColors.brandYellow
                                            : const Color(0xFFCBD5E1),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: AnimatedAlign(
                                        duration:
                                            const Duration(milliseconds: 180),
                                        alignment: _isFrequent
                                            ? Alignment.centerRight
                                            : Alignment.centerLeft,
                                        child: Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            color: _isFrequent
                                                ? AppColors.brandDarkSurface
                                                : Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: const [AppShadows.soft],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Notas operativas (`sellers.notes` del modelo MVP)
                            _buildFieldLabel('NOTAS OPERATIVAS (OPCIONAL)'),
                            const SizedBox(height: 4),
                            _buildIconInput(
                              controller: _notesCtrl,
                              hint: 'Horarios, observaciones de pesaje...',
                              icon: Icons.notes_rounded,
                              iconColor: AppColors.brandMuted,
                              maxLines: 2,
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
                    // Guardar Vendedor en Ámbar Dorado (2/3)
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
                                      ? 'Guardar Vendedor'
                                      : 'Registrar Vendedor'),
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

  // ── Hero / Profile Summary Card (Navy #1D2B4F) ─────────────────────────────
  Widget _buildProfileSummaryCard() {
    final displayName = _nameCtrl.text.trim().isEmpty
        ? 'Nuevo Vendedor'
        : _nameCtrl.text.trim();
    final displayCode = _codeCtrl.text.trim().isEmpty
        ? widget.suggestedNewCode
        : _codeCtrl.text.trim().toUpperCase();
    final initials = _computeInitials(displayName);
    final subtitle = '${_sellerTypeDisplay(_sellerType)} • $_selectedZone';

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
            child: Row(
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
                          child: Center(
                            child: Icon(
                              _sellerType == 'empresa'
                                  ? Icons.apartment_rounded
                                  : Icons.edit_rounded,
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
                            decoration: const BoxDecoration(
                              color: Color(0xFF34D399),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'Activo',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF34D399),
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
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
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
                          if (_tariffKey != 'estandar' || _isFrequent)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.brandYellow.withValues(alpha: 0.20),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                _tariffKey == 'preferencial'
                                    ? '★ Preferencial +2%'
                                    : (_tariffKey == 'mayorista'
                                        ? '★ Mayorista +5%'
                                        : '★ Frecuente'),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandYellow,
                                ),
                              ),
                            ),
                        ],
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
    final selected = _sellerType == keyId;
    return GestureDetector(
      onTap: () => setState(() => _sellerType = keyId),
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

  Widget _buildMaterialChip(_MaterialOption opt) {
    final selected = _primaryMaterial == opt.label;
    return GestureDetector(
      onTap: () => setState(() => _primaryMaterial = opt.label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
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
              opt.icon,
              size: 15,
              color: selected
                  ? AppColors.brandDarkSurface
                  : AppColors.brandMuted,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                opt.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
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

  Widget _buildRateCard({
    required String keyId,
    required String title,
    required String subtitle,
    required bool highlightTrend,
  }) {
    final selected = _tariffKey == keyId;
    return GestureDetector(
      onTap: () => setState(() => _tariffKey = keyId),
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
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                color: selected
                    ? AppColors.brandYellowDeep
                    : AppColors.brandMuted,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (highlightTrend) ...[
                  const Icon(
                    Icons.trending_up_rounded,
                    size: 12,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 2),
                ],
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight:
                        highlightTrend ? FontWeight.w800 : FontWeight.w600,
                    color: highlightTrend
                        ? AppColors.success
                        : AppColors.brandMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentButton({
    required String methodKey,
    required String label,
    required IconData icon,
  }) {
    final selected = _preferredPayment == methodKey;
    return GestureDetector(
      onTap: () => setState(() => _preferredPayment = methodKey),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandDarkSurface : AppColors.surfacePure,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.brandDarkSurface : AppColors.borderWarm,
          ),
          boxShadow: selected ? const [AppShadows.soft] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? AppColors.brandYellow : AppColors.brandMuted,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? Colors.white : AppColors.brandMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MaterialOption {
  final String label;
  final IconData icon;

  const _MaterialOption({
    required this.label,
    required this.icon,
  });
}
