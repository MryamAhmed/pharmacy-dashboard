import '../../../../core/enums/pharmacy_status.dart';

/// A single pharmacy from `GET Dashboard/pharmacies`. The details screen
/// shows this same object (passed via the route's `extra`), so it holds
/// everything that screen displays.
class PharmacyEntity {
  PharmacyEntity({
    this.id,
    this.pharmacyName,
    this.pharmacyPhoneNumber,
    this.website,
    this.logo,
    this.taxCard,
    this.status,
    this.address,
    this.industry,
    this.ownerName,
    this.ownerPhoneNumber,
    this.ownerUniversity,
    this.ownerFaculty,
    this.ownerSpecification,
    this.ownerDateOfBirth,
    this.ownerGender,
    this.ownerNationalId,
  });
  String? id;
  String? pharmacyName;
  String? pharmacyPhoneNumber;
  String? website;
  String? logo;
  String? taxCard;

  /// API `verificationStatus`, e.g. "Pending".
  String? status;
  String? address;
  String? industry;
  String? ownerName;
  String? ownerPhoneNumber;
  String? ownerUniversity;
  String? ownerFaculty;
  String? ownerSpecification;
  String? ownerDateOfBirth;
  String? ownerGender;
  String? ownerNationalId;

  /// True when [status] is "Verified" or "Approved" (case-insensitive). The
  /// exact word the server uses after a verify isn't confirmed, so both are
  /// accepted, the same as the Approved filter chip.
  bool get isVerified => PharmacyStatus.isAnyOf(status, const [
    PharmacyStatus.verified,
    PharmacyStatus.approved,
  ]);

  /// The tax card file (`taxCard`), or null when the API sent nothing
  /// usable. Seen so far: a base64 `data:image/png;...` URI, but also junk
  /// like a 7-character string for test data.
  String? get taxCardDocument => _usableDocument(taxCard);

  /// The owner's national-ID file, or null when there isn't one. It reads
  /// `ownerNationalId`, which has only been seen as `null`; if the backend
  /// keeps a plain ID *number* there, this stays null (not a file).
  String? get nationalIdDocument => _usableDocument(ownerNationalId);

  // NOTE: the pharmacies response has NO pharmacy-license field yet, so
  // there is no `licenseDocument`; the license row's View button is
  // disabled.

  /// Name to show on cards: the pharmacy name, else the owner's name (the API
  /// sends `pharmacyName: null` for some pharmacies), else empty.
  String get displayName {
    final name = pharmacyName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    return ownerName?.trim() ?? '';
  }

  /// A value is a usable document only when it is an inline `data:` URI or
  /// an http(s) link. Anything else (plain text, an ID number) is ignored,
  /// so the preview screen is never handed something it can't open.
  static String? _usableDocument(String? value) {
    if (value == null) return null;
    final isFile = value.startsWith('data:') || value.startsWith('http');
    return isFile ? value : null;
  }

  /// Readable output in logs (BlocObserver printed `Instance of
  /// 'PharmacyEntity'`). Images are reduced to their length — they can be
  /// huge base64 strings.
  @override
  String toString() =>
      'PharmacyEntity(id: $id, name: $pharmacyName, status: $status, '
      'phone: $pharmacyPhoneNumber, owner: $ownerName, '
      'logo: ${logo?.length ?? 0} chars, taxCard: ${taxCard?.length ?? 0} chars)';
}
