import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/queries/farm_livestock_health_disease_query.dart';

@dao
abstract class DiseaseLivestockDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<DiseaseLivestockEntity> list);

  @Query('SELECT * FROM DiseaseLivestock')
  Future<List<DiseaseLivestockEntity>> getAll();

  @Query('SELECT * FROM DiseaseLivestock WHERE diseaseLivestockId = :id')
  Future<DiseaseLivestockEntity?> getById(int id);

  @Query('DELETE FROM DiseaseLivestock')
  Future<void> clear();

  @transaction
  Future<void> syncDiseaseLivestock(List<DiseaseLivestockEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('''
  SELECT dL.diseaseLivestockId       AS diseaseLivestockId,
       dL.Name                     AS diseaseLivestockName,
       dLS.Description             AS diseaseLivestockSymptomDescription,
       (SELECT pF.ImageUrl
        FROM DiseaseLivestockFile pF
        WHERE pF.diseaseLivestockId = dL.diseaseLivestockId
        ORDER BY RANDOM() LIMIT 1) AS thumbnail
  FROM DiseaseLivestock dL
         LEFT JOIN DiseaseLivestockSymptom dLS
                   ON dLS.diseaseLivestockId = dL.diseaseLivestockId
                       AND dLS.Position = (SELECT MIN(pos.Position)
                                           FROM DiseaseLivestockSymptom pos
                                           WHERE pos.diseaseLivestockId = dL.diseaseLivestockId)
  ORDER BY dL.diseaseLivestockId;
  ''')
  Future<List<FarmLivestockHealthDiseaseQuery>> getFarmLivestockHealthDiseases();
}
