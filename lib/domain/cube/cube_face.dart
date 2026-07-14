/// Las seis caras de un cubo. Vive en el dominio porque tanto la topología de
/// la superficie (dominio) como el renderizado 3D (framework) necesitan
/// identificar caras; la Regla de Dependencia impide que el dominio dependa del
/// framework, así que el identificador nace aquí.
///
/// El orden de declaración es estable: el culling del render itera
/// `CubeFace.values` en este orden.
enum CubeFace { front, back, right, left, top, bottom }
