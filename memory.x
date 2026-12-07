/* Experimental: Halcyon application partition from Splitkb DTS.
 * Do not flash until existing bootloader compatibility has been established.
 * Preserve 0xEC000..0xF4000 for settings and 0xF4000.. for bootloader.
 * RAM follows RMK's upstream nRF52840 Adafruit bootloader example.
 */
MEMORY
{
  FLASH : ORIGIN = 0x00026000, LENGTH = 0x000C6000
  RAM : ORIGIN = 0x20000008, LENGTH = 255K
}
