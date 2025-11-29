//
//  DataManager.h
//  CodigoVerde
//
//  Created by Guest User on 28/11/25.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface DataManager : NSObject

// Propiedad para guardar el total de CO2 ahorrado (o emitido)
@property (nonatomic, assign) double totalCo2;

@property (nonatomic, strong) NSMutableArray *activityHistory; // pars el historial

// Método para obtener la instancia compartida (el Singleton)
+ (instancetype)sharedManager;

// Método para registrar una actividad
// type: "recycling", "energy", etc.
// amount: la cantidad (kg, kWh, etc.)
- (void)addActivityType:(NSString *)type amount:(double)amount date:(NSDate *)date;

// Métodos para obtener sumas filtradas por tiempo
- (double)getCo2ForToday;
- (double)getCo2ForThisWeek;

@end

NS_ASSUME_NONNULL_END
