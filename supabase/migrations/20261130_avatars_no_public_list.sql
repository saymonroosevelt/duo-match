-- =============================================================
-- Fotos de perfil: impedir que qualquer pessoa liste o bucket.
--
-- Antes, a policy "Duo avatars public read" liberava SELECT em
-- storage.objects para todos (inclusive visitantes sem login).
-- Com isso, qualquer um conseguia listar as pastas (ids dos usuários)
-- e todas as fotos do bucket pela API de Storage.
--
-- O bucket continua público, então as fotos seguem abrindo pela URL
-- pública (/storage/v1/object/public/avatars/...), que é o que o app usa.
-- Só a LISTAGEM deixa de ser aberta: cada usuário enxerga apenas a
-- própria pasta (necessário para o upload com upsert).
-- =============================================================

drop policy if exists "Duo avatars public read" on storage.objects;

drop policy if exists "Duo avatars own read" on storage.objects;
create policy "Duo avatars own read"
on storage.objects for select to authenticated
using (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = auth.uid()::text
);
