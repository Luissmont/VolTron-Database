CREATE VIEW vw_project_validation AS
WITH project_totals AS (
    SELECT 
        pc.project_id,
        SUM(c.current_draw_ma * pc.quantity) AS total_consumed_ma,
        MAX(c.voltage_min) AS required_min_voltage,
        MIN(c.voltage_max) AS safe_max_voltage
    FROM project_components pc
    JOIN components c ON pc.component_id = c.id
    WHERE c.category != 'CEREBRO'
    GROUP BY pc.project_id
),
project_brain AS (
    SELECT 
        pc.project_id,
        c.name AS brain_name,
        c.logic_level AS brain_logic,
        c.max_supply_ma AS total_available_ma,
        c.voltage_max AS brain_voltage
    FROM project_components pc
    JOIN components c ON pc.component_id = c.id
    WHERE c.category = 'CEREBRO'
)
SELECT 
    p.id AS project_id,
    p.name AS project_name,
    pb.brain_name,
    COALESCE(pb.total_available_ma, 0) AS total_available_ma,
    COALESCE(pt.total_consumed_ma, 0) AS total_consumed_ma,
    (COALESCE(pb.total_available_ma, 0) - COALESCE(pt.total_consumed_ma, 0)) AS remaining_ma,
    
    CASE 
        WHEN COALESCE(pt.total_consumed_ma, 0) > COALESCE(pb.total_available_ma, 0) THEN TRUE 
        ELSE FALSE 
    END AS is_overloaded,
    
    CASE 
        WHEN COALESCE(pb.total_available_ma, 0) - COALESCE(pt.total_consumed_ma, 0) <= 50 THEN TRUE 
        ELSE FALSE 
    END AS is_critical_margin,

    CASE
        WHEN pt.required_min_voltage > pb.brain_voltage THEN 'VOLTAGE_TOO_LOW'
        WHEN pt.safe_max_voltage < pb.brain_voltage THEN 'VOLTAGE_TOO_HIGH'
        ELSE 'OK'
    END AS voltage_status

FROM projects p
LEFT JOIN project_brain pb ON p.id = pb.project_id
LEFT JOIN project_totals pt ON p.id = pt.project_id;