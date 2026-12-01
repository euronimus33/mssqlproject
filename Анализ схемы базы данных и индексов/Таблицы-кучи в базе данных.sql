select		t.object_id
			,s.name + '.' + t.name as [table]
			,p.rows
from		sys.tables t with (nolock)
join		sys.schemas s with (nolock) 
	on		t.schema_id = s.schema_id
cross apply (
				select	sum(p.rows) as [rows]
				from	sys.partitions p with (nolock)
				where	t.object_id = p.object_id
						and p.index_id = 0
			) p
where		t.is_memory_optimized = 0 
		and t.is_ms_shipped = 0
		and exists
					(
						select		1
						from		sys.indexes i with (nolock)
						where		t.object_id  = i.object_id 
									and i.index_id = 0
					)
order by	p.rows desc
option (recompile, maxdop 1)