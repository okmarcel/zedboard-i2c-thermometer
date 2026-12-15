#ifndef ADT7420_H
#define ADT7420_H

#include <stdint.h>

#define ADT7420_I2C_ADDRESS  0x48
#define ADT7420_DEVICE_ID    0xCB

#define ADT7420_REG_TEMP_MSB 0x00
#define ADT7420_REG_TEMP_LSB 0x01
#define ADT7420_REG_STATUS   0x02
#define ADT7420_REG_CONFIG   0x03
#define ADT7420_REG_ID       0x0B

#define ADT7420_CONFIG_RESOLUTION 0x80

#define ADT7420_TEMP_SCALE   128
#define ADT7420_TEMP_DEFAULT (25 * ADT7420_TEMP_SCALE)
#define ADT7420_TEMP_MIN     (-40 * ADT7420_TEMP_SCALE)
#define ADT7420_TEMP_MAX     (150 * ADT7420_TEMP_SCALE)
#define ADT7420_TEMP_RANGE   (ADT7420_TEMP_MAX - ADT7420_TEMP_MIN)
#define ADT7420_TEMP_STEP    64

typedef struct {
    int16_t temperature;
    uint8_t config;
} adt7420_t;

void adt7420_init(adt7420_t *device);

void adt7420_set_temperature(
    adt7420_t *device, int16_t temperature
);

int16_t adt7420_get_temperature(
    const adt7420_t *device
);

uint8_t adt7420_read_register(
    const adt7420_t *device, uint8_t address
);

void adt7420_write_register(
    adt7420_t *device, uint8_t address, uint8_t value
);

#endif
