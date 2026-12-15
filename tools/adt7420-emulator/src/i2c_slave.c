#include "i2c_slave.h"

#include "pico/stdlib.h"
#include "pico/i2c_slave.h"
#include "hardware/i2c.h"

#include <stdint.h>

#define I2C_PORT     i2c0
#define I2C_SDA_GPIO 4
#define I2C_SCL_GPIO 5
#define I2C_BAUDRATE 400000

static adt7420_t* sensor;

static uint8_t register_pointer = ADT7420_REG_TEMP_MSB;
static uint8_t address_received = 0;
static uint8_t read_started		= 0;
static uint8_t write_completed	= 0;

static adt7420_t read_snapshot;

static void i2c_handler(
    i2c_inst_t* i2c,
    i2c_slave_event_t event
) {
    switch (event) {
        case I2C_SLAVE_RECEIVE:
            while (i2c_get_read_available(i2c) > 0) {
                uint8_t data = i2c_read_byte_raw(i2c);

                if (!address_received) {
                    register_pointer = data;
                    address_received = 1;
                } else if (!write_completed) {
                    adt7420_write_register(
                        sensor,
                        register_pointer,
                        data
                    );

                    write_completed = 1;
                }
            }
            break;

        case I2C_SLAVE_REQUEST: {
            if (!read_started) {
                read_snapshot = *sensor;
                read_started = 1;
            }

            uint8_t data = adt7420_read_register(
                &read_snapshot,
                register_pointer
            );

            i2c_write_byte_raw(i2c, data);

            if (register_pointer == ADT7420_REG_TEMP_MSB) {
                register_pointer = ADT7420_REG_TEMP_LSB;
            }
            break;
        }

        case I2C_SLAVE_FINISH:
            address_received = 0;
            read_started = 0;
            write_completed = 0;
            break;
    }
}

void adt7420_i2c_init(adt7420_t* device) {
    sensor = device;

    i2c_init(I2C_PORT, I2C_BAUDRATE);

    gpio_set_function(I2C_SDA_GPIO, GPIO_FUNC_I2C);
    gpio_set_function(I2C_SCL_GPIO, GPIO_FUNC_I2C);

    i2c_slave_init(
        I2C_PORT,
        ADT7420_I2C_ADDRESS,
        i2c_handler
    );
}
