import 'package:claim_fight_ai/core/demo/demo_seed_data.dart';
import 'package:claim_fight_ai/core/utils/formatters.dart';
import 'package:claim_fight_ai/core/utils/validators.dart';
import 'package:claim_fight_ai/features/shared/data/mock_repository.dart';
import 'package:claim_fight_ai/features/shared/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Canonical Demo Data Consistency', () {
    test('primary claim matches approved canonical values', () {
      final claim = DemoSeedData.primaryClaim;
      expect(claim.id, 'CFA-2026-000123');
      expect(AppFormatters.date(claim.rejectionDate!), '14 Mar 2026');
      expect(AppFormatters.currency(claim.claimedAmount), '₹2,00,000');
      expect(claim.readiness.totalScore, 68);
      expect(claim.readiness.band, ReadinessBand.moreEvidenceNeeded);
      expect(claim.citedClause?.clauseNumber, 'Section 5.3.2');
      expect(claim.citedClause?.pageNumber, 14);
      expect(
        claim.citedClause?.excerpt,
        contains('SYNTHETIC DEMO POLICY'),
      );
      expect(claim.provenance, DataProvenance.syntheticDemo);
    });

    test('readiness rubric sums mathematically to exactly 68/100', () {
      final r = DemoSeedData.primaryClaimReadiness;
      expect(
        r.documentCompleteness +
            r.policyEvidence +
            r.rejectionClarity +
            r.medicalEvidence +
            r.missingInfoAssessment +
            r.inconsistencyAssessment,
        68,
      );
    });

    test('document counts derive dynamically from list', () {
      final claim = DemoSeedData.primaryClaim;
      expect(claim.coreDocumentsCount, 6);
      expect(claim.coreUploadedCount, 5);
      expect(claim.missingDocumentsCount, 1);
    });

    test('mock repository serves both demo claims cleanly', () {
      const repo = MockClaimFightRepository();
      final claims = repo.getClaims();
      expect(claims.length, 2);
      expect(repo.getClaimById('CFA-2026-000123')?.id, 'CFA-2026-000123');
      expect(repo.getClaimById('UNKNOWN'), isNull);
    });
  });

  group('Validators', () {
    test('email, phone, OTP, password validation', () {
      expect(AppValidators.isValidEmail('arun.kumar@example.in'), isTrue);
      expect(AppValidators.isValidEmail('invalid-email'), isFalse);
      expect(AppValidators.isValidIndianPhone('+91 98401 23456'), isTrue);
      expect(AppValidators.isValidIndianPhone('12345'), isFalse);
      expect(AppValidators.isValidOtp('123456'), isTrue);
      expect(AppValidators.isValidOtp('12ab56'), isFalse);
      expect(AppValidators.isStrongPassword('Strong@123'), isTrue);
      expect(AppValidators.isStrongPassword('short'), isFalse);
    });
  });
}
