select			t.object_id
				,s.name + '.' + t.name as [table]
				,i.name as [index]
				,i.is_disabled
				,p.rows		
from			sys.tables t with (nolock)
	join		sys.schemas s with (nolock)
		on		t.schema_id = s.schema_id
	join		sys.indexes i with (nolock)
		on		t.object_id = i.object_id
	cross apply 
				(
					select		sum(p.rows) as [rows]
					from		sys.partitions p with (nolock)
					where		i.object_id = p.object_id 
						and		i.index_id = p.index_id
				) p
where			t.is_memory_optimized = 0
			and i.type in (1,2) /*кластеризованные и некластеризованные индексы*/
			and i.is_hypothetical = 0
			and exists
						(
							select		*
							from		sys.index_columns ic with (nolock)
								join	sys.columns c with (nolock)
									on	ic.object_id = i.object_id
										and ic.column_id  = c.column_id
							where		ic.object_id = i.object_id 
										and ic.index_id = i.index_id 
										and ic.key_ordinal = 1
										and c.system_type_id = 36
						)
order by		p.[rows]
option			(recompile, maxdop 1)