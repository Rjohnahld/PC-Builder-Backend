const FORM_FACTORS = ['ATX', 'Micro-ATX', 'Mini-ITX'];
const RAM_TYPES = ['DDR4', 'DDR5'];

module.exports = {
    cpu: {
        table: 'cpu_specs',
        fields: [
            { name: 'socket', label: 'Socket (e.g. AM5)', type: 'text' },
            { name: 'cores', label: 'Cores', type: 'number' },
            { name: 'threads', label: 'Threads', type: 'number' },
            { name: 'base_clock_ghz', label: 'Base clock (GHz)', type: 'number', step: '0.1' },
            { name: 'boost_clock_ghz', label: 'Boost clock (GHz)', type: 'number', step: '0.1' },
            { name: 'tdp_w', label: 'TDP (W)', type: 'number' },
            { name: 'has_integrated_graphics', label: 'Integrated graphics', type: 'checkbox' }
        ]
    },
    motherboard: {
        table: 'motherboard_specs',
        fields: [
            { name: 'socket', label: 'Socket', type: 'text' },
            { name: 'chipset', label: 'Chipset', type: 'text' },
            { name: 'form_factor', label: 'Form factor', type: 'select', options: FORM_FACTORS },
            { name: 'ram_type', label: 'RAM type', type: 'select', options: RAM_TYPES },
            { name: 'ram_slots', label: 'RAM slots', type: 'number' },
            { name: 'max_ram_gb', label: 'Max RAM (GB)', type: 'number' },
            { name: 'm2_slots', label: 'M.2 slots', type: 'number' }
        ]
    },
    ram: {
        table: 'ram_specs',
        fields: [
            { name: 'ram_type', label: 'RAM type', type: 'select', options: RAM_TYPES },
            { name: 'capacity_gb', label: 'Total capacity (GB)', type: 'number' },
            { name: 'modules', label: 'Number of sticks', type: 'number' },
            { name: 'speed_mhz', label: 'Speed (MHz)', type: 'number' }
        ]
    },
    gpu: {
        table: 'gpu_specs',
        fields: [
            { name: 'chipset', label: 'Chipset (e.g. GeForce RTX 5070)', type: 'text' },
            { name: 'vram_gb', label: 'VRAM (GB)', type: 'number' },
            { name: 'length_mm', label: 'Length (mm)', type: 'number' },
            { name: 'tdp_w', label: 'TDP (W)', type: 'number' },
            { name: 'recommended_psu_w', label: 'Recommended PSU (W)', type: 'number' }
        ]
    },
    storage: {
        table: 'storage_specs',
        fields: [
            { name: 'type', label: 'Type', type: 'select', options: ['NVMe SSD', 'SATA SSD', 'HDD'] },
            { name: 'capacity_gb', label: 'Capacity (GB)', type: 'number' }
        ]
    },
    psu: {
        table: 'psu_specs',
        fields: [
            { name: 'wattage', label: 'Wattage (W)', type: 'number' },
            { name: 'efficiency', label: 'Efficiency (e.g. 80+ Gold)', type: 'text' },
            { name: 'modular', label: 'Modular', type: 'select', options: ['Full', 'Semi', 'None'] }
        ]
    },
    case: {
        table: 'case_specs',
        fields: [
            { name: 'max_form_factor', label: 'Largest board it fits', type: 'select', options: FORM_FACTORS },
            { name: 'max_gpu_length_mm', label: 'Max GPU length (mm)', type: 'number' },
            { name: 'max_cooler_height_mm', label: 'Max cooler height (mm)', type: 'number' }
        ]
    },
    cooler: {
        table: 'cooler_specs',
        fields: [
            { name: 'type', label: 'Type', type: 'select', options: ['Air', 'AIO'] },
            { name: 'height_mm', label: 'Height (mm, air coolers only)', type: 'number', required: false }
        ],
        // saved to cooler_sockets, not cooler_specs
        extraFields: [
            { name: 'sockets', label: 'Supported sockets (comma separated, e.g. AM5, AM4, LGA1700)', type: 'text' }
        ]
    }
};