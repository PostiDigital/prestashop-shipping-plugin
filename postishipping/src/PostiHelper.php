<?php

namespace Posti\PrestaShop\Postishipping;

class PostiHelper
{
    public static function getOverrideConfig()
    {
        $configFile = __DIR__ . '/../posticonfig.json';
        if (!is_file($configFile)) {
            return null;
        }

        $config = @json_decode(file_get_contents($configFile), true);

        return is_array($config) ? $config : null;
    }

    public static function keyExists($key, &$array)
    {
        if (!$array || !is_array($array)) {
            return false;
        }

        return (isset($array[$key]) || array_key_exists($key, $array));
    }

    /**
     * @return bool True if API request logging is enabled in module settings
     */
    public static function isRequestLoggingEnabled(): bool
    {
        return (bool) \Configuration::get('POSTISHIPPING_LOG_REQUESTS');
    }

    /**
     * Write API request/response data to PrestaShop logs when request logging is enabled.
     *
     * @param string $title Short description, e.g. "createShipment request"
     * @param mixed $data Any data; non-string values are JSON encoded
     * @param string|null $objectType Optional related object type, e.g. "Order"
     * @param int|null $objectId Optional related object ID
     */
    public static function logRequest($title, $data = null, $objectType = null, $objectId = null)
    {
        if (!self::isRequestLoggingEnabled()) {
            return;
        }

        $message = 'PostiShipping ' . $title;
        if ($data !== null) {
            $message .= ': ' . (is_string($data)
                ? $data
                : json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PARTIAL_OUTPUT_ON_ERROR));
        }

        if (self::isPs17()) {
            $message = self::sanitizeLogMessageForPs17($message);
        }

        try {
            \PrestaShopLogger::addLog($message, 1, null, $objectType ?: 'PostiShipping', (int) $objectId, true);
        } catch (\Throwable $e) {
            // Logging must never break the actual API flow
        }
    }

    /**
     * PS 1.7 validates log messages with Validate::isMessage() (rejects < > { })
     * and stores them in a TEXT column (64 KB). Replace forbidden characters with
     * visually similar fullwidth ones and trim the message to fit the column.
     *
     * @param string $message
     *
     * @return string
     */
    private static function sanitizeLogMessageForPs17($message)
    {
        $message = strtr($message, [
            '{' => '｛',
            '}' => '｝',
            '<' => '＜',
            '>' => '＞',
        ]);

        $maxBytes = 65000;
        if (strlen($message) > $maxBytes) {
            $message = mb_strcut($message, 0, $maxBytes - 20, 'UTF-8') . ' ...[truncated]';
        }

        return $message;
    }

    /**
     * Build a human readable admin menu path using PrestaShop's own tab translations,
     * e.g. ['AdminAdvancedParameters', 'AdminLogs'] => "Advanced Parameters > Logs".
     *
     * @param string[] $path Admin tab class names
     * @param string $separator
     * @param int|null $idLang Defaults to current context language
     *
     * @return string
     */
    public static function getAdminMenuPath(array $path, $separator = '>', $idLang = null)
    {
        $idLang = (int) ($idLang ?: \Context::getContext()->language->id);
        $names = [];

        foreach ($path as $className) {
            $idTab = (int) \Tab::getIdFromClassName($className);
            $name = '';
            if ($idTab) {
                $tab = new \Tab($idTab, $idLang);
                $name = is_array($tab->name) ? reset($tab->name) : (string) $tab->name;
            }
            $names[] = $name !== '' ? $name : $className;
        }

        return implode(' ' . trim($separator) . ' ', $names);
    }

    /**
     * @return bool True if PrestaShop version is 1.7.x
     */
    public static function isPs17(): bool
    {
        return version_compare(_PS_VERSION_, '8.0.0', '<');
    }

    /**
     * @return bool True if PrestaShop version is 8.x
     */
    public static function isPs8(): bool
    {
        return version_compare(_PS_VERSION_, '8.0.0', '>=') && version_compare(_PS_VERSION_, '9.0.0', '<');
    }

    /**
     * @return bool True if PrestaShop version is 9.x
     */
    public static function isPs9(): bool
    {
        return version_compare(_PS_VERSION_, '9.0.0', '>=');
    }

    /**
     * Returns CSS-friendly PS version identifier: "17", "8", or "9".
     */
    public static function getPsVersionClass(): string
    {
        if (self::isPs9()) {
            return '9';
        }
        if (self::isPs8()) {
            return '8';
        }
        return '17';
    }

    /**
     * Returns CSS-friendly PS admin theme identifier.
     * For PS 1.7.x returns "classic", for PS 8.x and above returns "modern".
     * If ps_edition_basic module is active, returns "modern" regardless of version.
     */
    public static function getPsAdminThemeClass(): string
    {
        if (self::isPs17() || !\Module::isEnabled('ps_edition_basic')) {
            return 'classic';
        }

        return 'modern';
    }

    /**
     * Checks if order was paid with one of the payment modules configured as COD.
     *
     * @param \Order $order
     *
     * @return bool
     */
    public static function isCodOrder($order)
    {
        $codModulesRaw = (string) \Configuration::get('POSTISHIPPING_COD_MODULES');
        if ($codModulesRaw === '') {
            return false;
        }

        $codModules = array_map('trim', explode(',', $codModulesRaw));

        return in_array($order->module, $codModules, true);
    }

    /**
     * Returns COD (3101) specifiers data for given order.
     *
     * @param \Order $order
     *
     * @return array
     */
    public static function getCodSpec($order)
    {
        return [
            'amount' => round((float) $order->total_paid_tax_incl, 2),
            'account' => \Configuration::get('POSTISHIPPING_COD_ACCOUNT') ?: '',
            'reference' => self::generateCodReference($order->id),
            'codbic' => \Configuration::get('POSTISHIPPING_COD_CODBIC') ?: '',
        ];
    }

    /**
     * Generates reference code for COD using supplied ID (usualy order iD).
     * ID must be min. 3 digits long for correct calculation,
     * if given id is less than 3 digits it will be padded with given symbol (DEFAULT: '0')
     * eg. 1 => 001 
     * 
     * @param int|string $id
     * 
     * @return string Generated reference code
     */
    public static function generateCodReference($id, $pad = '0')
    {
        // pad if needed
        $id = str_pad(strval($id), 3, $pad, STR_PAD_LEFT);

        $weights = array(7, 3, 1);
        $sum = 0;
        $base = str_split($id);
        $reversed_base = array_reverse($base);
        $reversed_base_length = count($reversed_base);
        for ($i = 0; $i < $reversed_base_length; $i++) {
            $sum += $reversed_base[$i] * $weights[$i % 3];
        }
        $checksum = (10 - $sum % 10) % 10;
        return implode('', $base) . $checksum;
    }
}
