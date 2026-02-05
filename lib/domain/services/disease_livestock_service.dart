import 'package:v3_climatica_app/data/db/entities/disease_livestock_classification_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_prevention_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_symptom_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_transmission_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_treatment_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_classification_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_prevention_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_symptom_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_transmission_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_treatment_repository.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_file_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_prevention_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_symptom_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_transmission_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_treatment_model.dart';
import 'package:v3_climatica_app/domain/models/library_disease_livestock_model.dart';

class DiseaseLivestockService {
  final DiseaseLivestockRepository diseaseLivestockRepository;
  final DiseaseLivestockClassificationRepository diseaseLivestockClassificationRepository;
  final DiseaseLivestockFileRepository diseaseLivestockFileRepository;
  final DiseaseLivestockPreventionRepository diseaseLivestockPreventionRepository;
  final DiseaseLivestockSymptomRepository diseaseLivestockSymptomRepository;
  final DiseaseLivestockTransmissionRepository diseaseLivestockTransmissionRepository;
  final DiseaseLivestockTreatmentRepository diseaseLivestockTreatmentRepository;

  DiseaseLivestockService({
    required this.diseaseLivestockRepository,
    required this.diseaseLivestockClassificationRepository,
    required this.diseaseLivestockFileRepository,
    required this.diseaseLivestockPreventionRepository,
    required this.diseaseLivestockSymptomRepository,
    required this.diseaseLivestockTransmissionRepository,
    required this.diseaseLivestockTreatmentRepository,
  });

  Future<LibraryDiseaseLivestockModel> loadLibraryDisease(int diseaseLivestockId) async {
    final results = await Future.wait([
      diseaseLivestockRepository.getById(diseaseLivestockId),
      diseaseLivestockClassificationRepository.getAll(),
      diseaseLivestockFileRepository.getByDiseaseLivestockId(diseaseLivestockId),
      diseaseLivestockPreventionRepository.getByDiseaseLivestockId(diseaseLivestockId),
      diseaseLivestockSymptomRepository.getByDiseaseLivestockId(diseaseLivestockId),
      diseaseLivestockTransmissionRepository.getByDiseaseLivestockId(diseaseLivestockId),
      diseaseLivestockTreatmentRepository.getByDiseaseLivestockId(diseaseLivestockId),
    ]);

    final diseaseLivestockEntity = (results[0] as DiseaseLivestockEntity);

    final diseaseLivestockModel = DiseaseLivestockModel(
      diseaseLivestockId: diseaseLivestockEntity.diseaseLivestockId,
      name: diseaseLivestockEntity.name,
      status: diseaseLivestockEntity.status,
      diseaseLivestockClassificationId: diseaseLivestockEntity.diseaseLivestockClassificationId,
      causalAgent: diseaseLivestockEntity.causalAgent,
      thumbnail: diseaseLivestockEntity.thumbnail,
    );

    final diseaseLivestockClassifications =
        (results[1] as List<DiseaseLivestockClassificationEntity>)
            .map(
              (dLC) => DiseaseLivestockClassificationModel(
                diseaseLivestockClassificationId: dLC.diseaseLivestockClassificationId,
                name: dLC.name,
                status: dLC.status,
              ),
            )
            .toList();

    final diseaseLivestockFiles = (results[2] as List<DiseaseLivestockFileEntity>)
        .map(
          (dLF) => DiseaseLivestockFileModel(
            diseaseLivestockId: dLF.diseaseLivestockId,
            fileId: dLF.fileId,
            imageUrl: dLF.imageUrl,
          ),
        )
        .toList();

    final diseaseLivestockPreventions = (results[3] as List<DiseaseLivestockPreventionEntity>)
        .map(
          (dLP) => DiseaseLivestockPreventionModel(
            diseaseLivestockPreventionId: dLP.diseaseLivestockPreventionId,
            diseaseLivestockId: dLP.diseaseLivestockId,
            description: dLP.description,
            position: dLP.position,
          ),
        )
        .toList();

    final diseaseLivestockSymptoms = (results[4] as List<DiseaseLivestockSymptomEntity>)
        .map(
          (dLS) => DiseaseLivestockSymptomModel(
            diseaseLivestockSymptomId: dLS.diseaseLivestockSymptomId,
            diseaseLivestockId: dLS.diseaseLivestockId,
            description: dLS.description,
            position: dLS.position,
          ),
        )
        .toList();

    final diseaseLivestockTransmissions = (results[5] as List<DiseaseLivestockTransmissionEntity>)
        .map(
          (dLT) => DiseaseLivestockTransmissionModel(
            diseaseLivestockTransmissionId: dLT.diseaseLivestockTransmissionId,
            diseaseLivestockId: dLT.diseaseLivestockId,
            description: dLT.description,
            position: dLT.position,
          ),
        )
        .toList();

    final diseaseLivestockTreatments = (results[6] as List<DiseaseLivestockTreatmentEntity>)
        .map(
          (dLT) => DiseaseLivestockTreatmentModel(
            diseaseLivestockTreatmentId: dLT.diseaseLivestockTreatmentId,
            diseaseLivestockId: dLT.diseaseLivestockId,
            description: dLT.description,
            position: dLT.position,
          ),
        )
        .toList();

    return LibraryDiseaseLivestockModel(
      diseaseLivestockModel: diseaseLivestockModel,
      diseaseLivestockClassifications: diseaseLivestockClassifications,
      diseaseLivestockFiles: diseaseLivestockFiles,
      diseaseLivestockPreventions: diseaseLivestockPreventions,
      diseaseLivestockSymptoms: diseaseLivestockSymptoms,
      diseaseLivestockTransmissions: diseaseLivestockTransmissions,
      diseaseLivestockTreatments: diseaseLivestockTreatments,
    );
  }

  Future<LibraryDiseaseLivestockModel> loadLibraryDiseases() async {
    final results = await Future.wait([
      diseaseLivestockClassificationRepository.getAll(),
      diseaseLivestockFileRepository.getAll(),
      diseaseLivestockPreventionRepository.getAll(),
      diseaseLivestockSymptomRepository.getAll(),
      diseaseLivestockTransmissionRepository.getAll(),
      diseaseLivestockTreatmentRepository.getAll(),
    ]);

    try {
      final diseaseLivestockClassifications =
          (results[0] as List<DiseaseLivestockClassificationEntity>)
              .map(
                (dLC) => DiseaseLivestockClassificationModel(
                  diseaseLivestockClassificationId: dLC.diseaseLivestockClassificationId,
                  name: dLC.name,
                  status: dLC.status,
                ),
              )
              .toList();

      final diseaseLivestockFiles = (results[1] as List<DiseaseLivestockFileEntity>)
          .map(
            (dLF) => DiseaseLivestockFileModel(
              diseaseLivestockId: dLF.diseaseLivestockId,
              fileId: dLF.fileId,
              imageUrl: dLF.imageUrl,
            ),
          )
          .toList();

      final diseaseLivestockPreventions = (results[2] as List<DiseaseLivestockPreventionEntity>)
          .map(
            (dLP) => DiseaseLivestockPreventionModel(
              diseaseLivestockPreventionId: dLP.diseaseLivestockPreventionId,
              diseaseLivestockId: dLP.diseaseLivestockId,
              description: dLP.description,
              position: dLP.position,
            ),
          )
          .toList();

      final diseaseLivestockSymptoms = (results[3] as List<DiseaseLivestockSymptomEntity>)
          .map(
            (dLS) => DiseaseLivestockSymptomModel(
              diseaseLivestockSymptomId: dLS.diseaseLivestockSymptomId,
              diseaseLivestockId: dLS.diseaseLivestockId,
              description: dLS.description,
              position: dLS.position,
            ),
          )
          .toList();

      final diseaseLivestockTransmissions = (results[4] as List<DiseaseLivestockTransmissionEntity>)
          .map(
            (dLT) => DiseaseLivestockTransmissionModel(
              diseaseLivestockTransmissionId: dLT.diseaseLivestockTransmissionId,
              diseaseLivestockId: dLT.diseaseLivestockId,
              description: dLT.description,
              position: dLT.position,
            ),
          )
          .toList();

      final diseaseLivestockTreatments = (results[5] as List<DiseaseLivestockTreatmentEntity>)
          .map(
            (dLT) => DiseaseLivestockTreatmentModel(
              diseaseLivestockTreatmentId: dLT.diseaseLivestockTreatmentId,
              diseaseLivestockId: dLT.diseaseLivestockId,
              description: dLT.description,
              position: dLT.position,
            ),
          )
          .toList();

      return LibraryDiseaseLivestockModel(
        diseaseLivestockModel: DiseaseLivestockModel(
          diseaseLivestockId: 0,
          name: '',
          status: false,
          causalAgent: '',
          diseaseLivestockClassificationId: 0,
        ),
        diseaseLivestockClassifications: diseaseLivestockClassifications,
        diseaseLivestockFiles: diseaseLivestockFiles,
        diseaseLivestockPreventions: diseaseLivestockPreventions,
        diseaseLivestockSymptoms: diseaseLivestockSymptoms,
        diseaseLivestockTransmissions: diseaseLivestockTransmissions,
        diseaseLivestockTreatments: diseaseLivestockTreatments,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<DiseaseLivestockModel>> loadDiseaseLivestock() async {
    final entities = await diseaseLivestockRepository.getAll();
    return entities
        .map(
          (e) => DiseaseLivestockModel(
            diseaseLivestockId: e.diseaseLivestockId,
            name: e.name,
            status: e.status,
            diseaseLivestockClassificationId: e.diseaseLivestockClassificationId,
            causalAgent: e.causalAgent,
            thumbnail: e.thumbnail,
          ),
        )
        .toList();
  }
}
