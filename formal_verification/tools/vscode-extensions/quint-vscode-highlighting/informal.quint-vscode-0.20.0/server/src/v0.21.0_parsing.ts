import {
  IdGenerator,
  ParserPhase4,
  fileSourceResolver,
  parsePhase1fromText,
  parsePhase2sourceResolution,
  parsePhase3importAndNameResolution,
  parsePhase4toposort,
} from '@informalsystems/quint'
import { basename, dirname } from 'path'
import { URI } from 'vscode-uri'
import { flow } from 'lodash'

export function parseDocument(idGenerator: IdGenerator, uri: URI, text: string): ParserPhase4 {
  const result: ParserPhase4 = flow([
    () => parsePhase1fromText(idGenerator, text, uri.fsPath),
    phase1Data => {
      const filesystem = fileSourceResolver()
      // Keep source names on the same filesystem paths used to load imports.
      const resolver = {
        ...filesystem,
        lookupPath(basepath: string, importPath: string) {
          const lookup = filesystem.lookupPath(basepath, importPath)
          return { ...lookup, toSourceName: () => lookup.normalizedPath }
        },
      }
      const mainPath = resolver.lookupPath(dirname(uri.fsPath), basename(uri.fsPath))
      return parsePhase2sourceResolution(idGenerator, resolver, mainPath, phase1Data)
    },
    parsePhase3importAndNameResolution,
    parsePhase4toposort,
  ])()
  return result
}
