import { getSupabaseClient } from '../../../shared/supabase'

export async function getSubjects() {
  const { data, error } = await getSupabaseClient()
    .from('subjects')
    .select('id, name')
    .order('name')

  if (error) {
    throw error
  }

  return data
}

export async function getSubjectPackages(subjectId) {
  const client = getSupabaseClient()
  const [subjectResult, packagesResult] = await Promise.all([
    client
      .from('subjects')
      .select('id, name')
      .eq('id', subjectId)
      .maybeSingle(),
    client
      .from('packages')
      .select('id, name, description, classes(label), questions(count)')
      .eq('subject_id', subjectId)
      .order('name'),
  ])

  if (subjectResult.error) {
    throw subjectResult.error
  }
  if (packagesResult.error) {
    throw packagesResult.error
  }
  if (!subjectResult.data) {
    throw new Error('Mata pelajaran tidak ditemukan.')
  }

  const packages = packagesResult.data.map((packageRow) => {
    const questionCounts = packageRow.questions
    const classLabel = packageRow.classes?.label
    if (
      !Array.isArray(questionCounts)
      || questionCounts.length !== 1
      || typeof questionCounts[0].count !== 'number'
    ) {
      throw new Error('Jumlah soal pada paket tidak dapat dibaca.')
    }
    if (typeof classLabel !== 'string') {
      throw new Error('Kelas pada paket tidak dapat dibaca.')
    }

    return {
      id: packageRow.id,
      name: packageRow.name,
      description: packageRow.description,
      classLabel,
      questionCount: questionCounts[0].count,
    }
  })

  return {
    subject: subjectResult.data,
    packages,
  }
}

export async function getPackage(subjectId, packageId) {
  const { data, error } = await getSupabaseClient()
    .from('packages')
    .select('id, name, subject_id')
    .eq('id', packageId)
    .eq('subject_id', subjectId)
    .maybeSingle()

  if (error) {
    throw error
  }
  if (!data) {
    throw new Error('Paket tidak ditemukan.')
  }

  return data
}
