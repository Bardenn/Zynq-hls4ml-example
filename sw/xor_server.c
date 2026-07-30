#include "bspconfig.h"
#include "xgpio_l.h"
#include "xil_io.h"
#include "xparameters.h"
#include "xuartps_hw.h"

#define COMMAND_REG (XPAR_XOR_GPIO_BASEADDR + XGPIO_DATA_OFFSET)
#define STATUS_REG  (COMMAND_REG + XGPIO_CHAN_OFFSET)

static char predict(unsigned inputs)
{
    /* Status bit 1 echoes the last completed request's toggle. */
    unsigned toggle = ((Xil_In32(STATUS_REG) >> 1) & 1u) ^ 1u;
    Xil_Out32(COMMAND_REG, (toggle << 2) | inputs);

    for (unsigned poll = 0; poll < 1000000u; ++poll) {
        unsigned status = Xil_In32(STATUS_REG);
        if (((status >> 1) & 1u) == toggle)
            return (status & 1u) ? '1' : '0';
    }
    return 'E';
}

int main(void)
{
    for (;;) {
        char request = XUartPs_RecvByte(STDIN_BASEADDRESS);
        if (request == '\r' || request == '\n')
            continue;

        char reply = 'E';
        if (request >= '0' && request <= '3')
            reply = predict((unsigned)(request - '0'));

        XUartPs_SendByte(STDOUT_BASEADDRESS, reply);
        XUartPs_SendByte(STDOUT_BASEADDRESS, '\n');
    }
}
