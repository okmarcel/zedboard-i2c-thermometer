#include "pico/stdlib.h"
#include "hardware/adc.h"
#include "hardware/sync.h"
#include <stdlib.h>
#include <stdint.h>
#include <stdio.h>
#include "adt7420.h"
#include "i2c_slave.h"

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

	adt7420_i2c_init(&sensor);

	while (1) {
		uint16_t adc_value = adc_read();

		int16_t temperature_raw = ADT7420_TEMP_MIN
			+ ((int32_t)adc_value * ADT7420_TEMP_RANGE) / ADC_MAX;

		uint32_t irq_state = save_and_disable_interrupts();

		adt7420_set_temperature(&sensor, temperature_raw);

		uint8_t id = adt7420_read_register(
			&sensor, ADT7420_REG_ID
		);
		uint8_t msb = adt7420_read_register(
			&sensor, ADT7420_REG_TEMP_MSB
		);
		uint8_t lsb = adt7420_read_register(
			&sensor, ADT7420_REG_TEMP_LSB
		);
		uint8_t config = adt7420_read_register(
			&sensor, ADT7420_REG_CONFIG
		);

		restore_interrupts(irq_state);

		int32_t temp_abs = abs(temperature_raw);

		printf(
			"ADC: %4u | ID: 0x%02X | CFG: 0x%02X | "
			"REG: 0x%02X%02X | TEMP: %s%d.%02d C\n",
			(unsigned)adc_value,
			(unsigned)id,
			(unsigned)config,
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
