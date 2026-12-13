import { cn } from '@/lib/cn';

export interface LogoProps {
  className?: string;
  /**
   * Quando `true`, mostra apenas o emblema (sem o texto NEO ENERGY embaixo).
   * Útil em barras compactas onde só cabe um ícone.
   */
  mark?: boolean;
  /**
   * Altura em px da imagem renderizada.
   * Padrão: 48px (compacto, ideal para cabeçalhos). Use 96-160 para hero/splash.
   */
  size?: number;
}

/**
 * Logo oficial da NeoEnergy.
 *
 * A imagem fonte (`/logo.png`) é a composição completa: emblema circular
 * (turbina + painel solar + onda + folha) + wordmark "NEO ENERGY" + tagline.
 *
 * Em contextos compactos passamos `mark` para esconder o wordmark via
 * crop CSS, deixando só o emblema visível.
 */
export function Logo({ className, mark = false, size = 48 }: LogoProps) {
  if (mark) {
    // Mostra só o emblema (parte superior da imagem). Recorta via
    // object-position + altura calculada para "ver" apenas o círculo.
    return (
      <span
        className={cn(
          'inline-block overflow-hidden align-middle select-none',
          className,
        )}
        style={{ width: size, height: size }}
        aria-label="NeoEnergy"
      >
        <img
          src="/logo.png"
          alt=""
          aria-hidden
          draggable={false}
          style={{
            width: size * 1.05,
            height: 'auto',
            // A imagem original tem ~52% de altura ocupada pelo emblema.
            // Deslocamos para cima e ampliamos para enquadrar só o círculo.
            marginTop: -size * 0.08,
            marginLeft: -size * 0.025,
            display: 'block',
          }}
        />
      </span>
    );
  }

  return (
    <span
      className={cn('inline-flex items-center align-middle select-none', className)}
      aria-label="NeoEnergy"
    >
      <img
        src="/logo.png"
        alt="NeoEnergy"
        draggable={false}
        style={{ height: size, width: 'auto', display: 'block' }}
      />
    </span>
  );
}
