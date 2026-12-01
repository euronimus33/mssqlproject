select			top 25
				t.object_id
				,t.type_desc
				,s.name + '.' + t.name as [table]
				,sum(ips.record_count) as [rows]
				,sum(ips.forwarded_record_count) as [forwarding_pointers]																		--количество указателей
				,sum(ips.avg_page_space_used_in_percent * ips.page_count) / nullif(sum(ips.page_count),0) as [internal fragmentation %]			--внутренняя фрагментация
from			sys.tables t with (nolock)
	join		sys.schemas s with (nolock)
		on		t.schema_id = s.schema_id
	cross apply sys.dm_db_index_physical_stats(db_id(), t.object_id, 0, null, 'detailed') ips
where			t.is_memory_optimized = 0
			and t.is_ms_shipped = 0
			and exists
						(
							select		*
							from		sys.indexes i with (nolock)
							where		t.object_id = i.object_id 
									and i.index_id = 0
						)
group by		t.object_id
				,t.type_desc
				,s.name
				,t.name
order by		[forwarding_pointers] desc
option			(recompile, maxdop 1)

/*
Лечение от фрагментации таблиц куч
alter table dbo.FactFinance rebuild 
*/
