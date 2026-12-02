{{ config(cluster_by=['event_name', 'user_id']) }}

with source as (
    select * from {{ source('firebase', 'events') }}
),

renamed as (
    select
        to_hex(md5(concat(
            user_pseudo_id, '|',
            cast(event_timestamp as string), '|',
            event_name, '|',
            to_json_string(event_params)
        ))) as event_id,
        user_pseudo_id as user_id,
        parse_date('%Y%m%d', event_date) as event_date,
        timestamp_micros(event_timestamp) as event_at,
        event_name,
        platform,
        geo.country as country,
        device.category as device_category,
        app_info.version as app_version,
        {{ event_param('level_name', 'string') }} as level_name,
        {{ event_param('score', 'number') }} as score,
        {{ event_param('engagement_time_msec', 'number') }} as engagement_time_msec,
        timestamp_micros(user_first_touch_timestamp) as user_first_touch_at
    from source
)

select * from renamed
qualify row_number() over (partition by event_id order by event_at) = 1