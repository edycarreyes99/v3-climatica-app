import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/queries/farm_livestock_health_parasite_query.dart';

@dao
abstract class ParasiteLivestockDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<ParasiteLivestockEntity> list);

  @Query('SELECT * FROM ParasiteLivestock')
  Future<List<ParasiteLivestockEntity>> getAll();

  @Query('DELETE FROM ParasiteLivestock')
  Future<void> clear();

  @transaction
  Future<void> syncParasiteLivestock(List<ParasiteLivestockEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM ParasiteLivestock WHERE parasiteLivestockId = :parasiteLivestockId')
  Future<ParasiteLivestockEntity?> getById(int parasiteLivestockId);

  @Query('''
  SELECT pL.ParasiteLivestockId      AS parasiteLivestockId,
       pL.Name                     AS parasiteLivestockName,
       pLD.Description             AS parasiteLivestockDamageDescription,
       (SELECT pF.ImageUrl
        FROM ParasiteFile pF
        WHERE pF.ParasiteId = pL.ParasiteLivestockId
        ORDER BY RANDOM() LIMIT 1) AS thumbnail
  FROM ParasiteLivestock pL
         LEFT JOIN ParasiteLivestockDamage pLD
                   ON pLD.ParasiteLivestockId = pL.ParasiteLivestockId
                       AND pLD.Position = (SELECT MIN(pos.Position)
                                           FROM ParasiteLivestockDamage pos
                                           WHERE pos.ParasiteLivestockId = pL.ParasiteLivestockId)
  ORDER BY pL.parasiteLivestockId
  ''')
  Future<List<FarmLivestockHealthParasiteQuery>> getFarmLivestockHealthParasites();
}
