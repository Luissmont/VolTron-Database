ALTER TABLE components
ADD CONSTRAINT chk_voltage_range CHECK (voltage_max >= voltage_min),
ADD CONSTRAINT chk_positive_current CHECK (current_draw_ma >= 0),
ADD CONSTRAINT chk_positive_supply CHECK (max_supply_ma >= 0);

ALTER TABLE components
ADD CONSTRAINT chk_cerebro_supply CHECK (
    (category = 'CEREBRO' AND max_supply_ma > 0) OR 
    (category != 'CEREBRO')
);

ALTER TABLE project_components
ADD CONSTRAINT chk_positive_quantity CHECK (quantity > 0);