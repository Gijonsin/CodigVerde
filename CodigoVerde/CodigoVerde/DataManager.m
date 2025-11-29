//
//  DataManager.m
//  CodigoVerde
//
//  Created by Guest User on 28/11/25.
//

#import "DataManager.h"

@implementation DataManager

+ (instancetype)sharedManager {
    static DataManager *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
        
        // --- AQUÍ EMPIEZA LA MAGIA DE LA PERSISTENCIA (CARGAR) ---
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        
        // 1. Recuperar el total de CO2
        sharedInstance.totalCo2 = [defaults doubleForKey:@"totalCo2"];
        
        // 2. Recuperar el historial
        // (NSUserDefaults devuelve un Array normal, necesitamos convertirlo a Mutable para poder agregarle cosas después)
        NSArray *savedHistory = [defaults objectForKey:@"activityHistory"];
        
        if (savedHistory) {
            sharedInstance.activityHistory = [savedHistory mutableCopy];
        } else {
            // Si es la primera vez que se usa la app, creamos una lista vacía
            sharedInstance.activityHistory = [[NSMutableArray alloc] init];
        }
        
        NSLog(@"Datos cargados. Total CO2: %.2f | Entradas: %lu", sharedInstance.totalCo2, (unsigned long)sharedInstance.activityHistory.count);
    });
    return sharedInstance;
}

- (void)addActivityType:(NSString *)type amount:(double)amount date:(NSDate *)date {
    double co2Saved = 0.0;

    // Fórmulas aproximadas (puedes ajustarlas)
    if ([type isEqualToString:@"recycling"]) {
        co2Saved = amount * 2.5; // 1kg reciclaje = 2.5kg CO2
    } else if ([type isEqualToString:@"energy"]) {
        co2Saved = amount * 0.5; // 1kWh energía = 0.5kg CO2
    } else if ([type isEqualToString:@"water"]) {
        co2Saved = amount * 0.2; // 1L agua = 0.2kg CO2
    } else if ([type isEqualToString:@"transport"]) {
        co2Saved = amount * 0.15; // 1km transporte eco = 0.15kg CO2
    }
    
    // 1. Sumar al total global
    self.totalCo2 += co2Saved;
    
    // 2. Crear el registro para el historial
    NSDictionary *entry = @{
        @"type": type,
        @"amount": @(amount),
        @"date": date,
        @"co2": @(co2Saved)
    };
    
    // 3. Guardarlo en la lista
    [self.activityHistory addObject:entry];
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        
    // Guardamos el número total
    [defaults setDouble:self.totalCo2 forKey:@"totalCo2"];
        
    // Guardamos la lista completa
    [defaults setObject:self.activityHistory forKey:@"activityHistory"];
        
    // Forzamos el guardado inmediato (opcional en iOS modernos, pero buena práctica para aprender)
    [defaults synchronize];
        
    NSLog(@"Datos guardados permanentemente.");
}

- (double)getCo2ForToday {
    double totalToday = 0.0;
    
    NSCalendar *calendar = [NSCalendar currentCalendar];
    
    for (NSDictionary *entry in self.activityHistory) {
        NSDate *entryDate = entry[@"date"];
        
        // Comparamos si es el mismo día que 'hoy'
        if ([calendar isDateInToday:entryDate]) {
            totalToday += [entry[@"co2"] doubleValue];
        }
    }
    return totalToday;
}

- (double)getCo2ForThisWeek {
    double totalWeek = 0.0;
    
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDate *now = [NSDate date];
    
    // Obtenemos la semana actual del año
    NSInteger currentWeek = [calendar component:NSCalendarUnitWeekOfYear fromDate:now];
    
    for (NSDictionary *entry in self.activityHistory) {
        NSDate *entryDate = entry[@"date"];
        NSInteger entryWeek = [calendar component:NSCalendarUnitWeekOfYear fromDate:entryDate];
        
        // Si es la misma semana, sumamos
        if (currentWeek == entryWeek) {
            totalWeek += [entry[@"co2"] doubleValue];
        }
    }
    return totalWeek;
}

@end
