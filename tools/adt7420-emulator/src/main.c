#include "pico/stdlib.h"
#include "hardware/adc.h"
#include <stdlib.h>
#include <stdint.h>
#include <stdio.h>
#include "adt7420.h"

#define POT_GPIO 26
#define POT_ADC  0
#define ADC_MAX  4095


int main(void) {
	stdio_init_all();

	adc_init();
	adc_gpio_init(POT_GPIO);
	adc_select_input(POT_ADC);

	adt7420_t sensor;
	adt7420_init(&sensor);

	while (1) {
		uint16_t adc_value = adc_read();

		int16_t temperature_raw = ADT7420_TEMP_MIN
			+ ((int32_t)adc_value * ADT7420_TEMP_RANGE) / ADC_MAX;

		adt7420_set_temperature(&sensor, temperature_raw);

		uint8_t id = adt7420_read_register(&sensor, ADT7420_REG_ID);
		uint8_t msb = adt7420_read_register(&sensor, ADT7420_REG_TEMP_MSB);
		uint8_t lsb = adt7420_read_register(&sensor, ADT7420_REG_TEMP_LSB);

		int32_t temp_abs = abs(temperature_raw);

		printf(
			"ADC: %4u | ID: 0x%02X | REG: 0x%02X%02X | TEMP: %s%d.%02d C\n",
			(unsigned)adc_value,
			(unsigned)id,
			(unsigned)msb,
			(unsigned)lsb,
			temperature_raw < 0 ? "-" : "",
			(int)(temp_abs / ADT7420_TEMP_SCALE),
			(int)((temp_abs % ADT7420_TEMP_SCALE) * 100 / ADT7420_TEMP_SCALE)
		);

		sleep_ms(250);
	}

	return EXIT_SUCCESS;
}
