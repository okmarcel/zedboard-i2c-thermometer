#include "adt7420.h"

void adt7420_init(adt7420_t *device) {
    device->temperature = ADT7420_TEMP_DEFAULT;
    device->config = 0x00;
}

void adt7420_set_temperature(
    adt7420_t *device, int16_t temperature
) {
    if (temperature < ADT7420_TEMP_MIN) {
        temperature = ADT7420_TEMP_MIN;
    } else if (temperature > ADT7420_TEMP_MAX) {
        temperature = ADT7420_TEMP_MAX;
    }

    device->temperature = temperature;
}

int16_t adt7420_get_temperature(
    const adt7420_t *device
) {
    return device->temperature;
}

uint8_t adt7420_read_register(
    const adt7420_t *device, uint8_t address
) {
    uint16_t raw = (uint16_t)device->temperature;

    if (!(device->config & ADT7420_CONFIG_RESOLUTION)) {
        raw &= 0xFFF8;
    }

    switch (address) {
        case ADT7420_REG_TEMP_MSB:
            return (uint8_t)(raw >> 8);

        case ADT7420_REG_TEMP_LSB:
            return (uint8_t)(raw & 0xFF);

        case ADT7420_REG_STATUS:
            return 0x00;

        case ADT7420_REG_CONFIG:
            return device->config;

        case ADT7420_REG_ID:
            return ADT7420_DEVICE_ID;

        default:
            return 0x00;
    }
}

void adt7420_write_register(
    adt7420_t *device, uint8_t address, uint8_t value
) {
    switch (address) {
        case ADT7420_REG_CONFIG:
            device->config = value;
            break;

        default:
            break;
    }
}
