// typescript
        "use client"

        import React, { useEffect, useRef, useState } from "react";
        import { useTheme } from "@/lib/context/theme-context";
        import LocalizedClientLink from "@/modules/common/components/localized-client-link";

        export type BottomNavKey = "home" | "about" | "cart" | "profile" | "faq";

        export type BottomNavProps = Omit<React.HTMLAttributes<HTMLDivElement>, "children"> & {
          activeKey?: BottomNavKey;
          defaultActiveKey?: BottomNavKey;
          onChange?: (key: BottomNavKey) => void;
          className?: string;
          ariaLabel?: string;
        };

        const ICONS: Record<BottomNavKey, React.ReactNode> = {
          home: (
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden>
              <path d="M15 21V13C15 12.7348 14.8946 12.4804 14.7071 12.2929C14.5196 12.1054 14.2652 12 14 12H10C9.73478 12 9.48043 12.1054 9.29289 12.2929C9.10536 12.4804 9 12.7348 9 13V21" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
              <path d="M3 10.0005C2.99993 9.70955 3.06333 9.4221 3.18579 9.1582C3.30824 8.89429 3.4868 8.66028 3.709 8.47248L10.709 2.47248C11.07 2.16739 11.5274 2 12 2C12.4726 2 12.93 2.16739 13.291 2.47248L20.291 8.47248C20.5132 8.66028 20.6918 8.89429 20.8142 9.1582C20.9367 9.4221 21.0001 9.70955 21 10.0005V19.0005C21 19.5309 20.7893 20.0396 20.4142 20.4147C20.0391 20.7898 19.5304 21.0005 19 21.0005H5C4.46957 21.0005 3.96086 20.7898 3.58579 20.4147C3.21071 20.0396 3 19.5309 3 19.0005V10.0005Z" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
          ),
          about: (
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden>
              <path d="M11.9991 2L15.1031 8.728L22.4611 9.601L17.0211 14.631L18.4651 21.899L11.9991 18.28L5.53311 21.9L6.97711 14.632L1.53711 9.6L8.89611 8.727L11.9991 2Z" stroke="currentColor" strokeWidth="1.5" strokeLinejoin="round"/>
            </svg>
          ),
          cart: (
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden>
              <path d="M3.55559 14.257C2.83759 10.904 2.47759 9.227 3.37859 8.114C4.27859 7 5.99359 7 9.42259 7H14.5786C18.0086 7 19.7216 7 20.6226 8.114C21.5236 9.228 21.1636 10.904 20.4456 14.257L20.0166 16.257C19.5296 18.53 19.2866 19.666 18.4616 20.333C17.6366 21 16.4746 21 14.1506 21H9.85059C7.52659 21 6.36459 21 5.54059 20.333C4.71459 19.666 4.47059 18.53 3.98459 16.257L3.55559 14.257Z" stroke="currentColor" strokeWidth="1.5"/>
              <path d="M8 12H16M10 15H14M18 9L15 3M6 9L9 3" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
          ),
          profile: (
            <svg width="22" height="22" viewBox="0 0 22 22" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden>
              <path d="M1 18.5C1 17.1739 1.52678 15.9021 2.46447 14.9645C3.40215 14.0268 4.67392 13.5 6 13.5H16C17.3261 13.5 18.5979 14.0268 19.5355 14.9645C20.4732 15.9021 21 17.1739 21 18.5C21 19.163 20.7366 19.7989 20.2678 20.2678C19.7989 20.7366 19.163 21 18.5 21H3.5C2.83696 21 2.20107 20.7366 1.73223 20.2678C1.26339 19.7989 1 19.163 1 18.5Z" stroke="currentColor" strokeWidth="1.5" strokeLinejoin="round"/>
              <path d="M11 8.5C13.0711 8.5 14.75 6.82107 14.75 4.75C14.75 2.67893 13.0711 1 11 1C8.92893 1 7.25 2.67893 7.25 4.75C7.25 6.82107 8.92893 8.5 11 8.5Z" stroke="currentColor" strokeWidth="1.5"/>
            </svg>
          ),
          faq: (
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden>
              <path d="M12 3C16.97 3 21 7.03 21 12C21 16.97 16.97 21 12 21C7.03 21 3 16.97 3 12C3 7.03 7.03 3 12 3Z" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
              <path d="M9 10C9 8.34 10.34 7 12 7C13.66 7 15 8.34 15 10C15 10.98 14.53 11.85 13.8 12.4C13.07 12.95 12.5 13 12 14" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
              <path d="M12 17V17.01" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
          ),
        };

        const ITEMS: { key: BottomNavKey; label: string; route: string }[] = [
          { key: "home", label: "Home", route: "/" },
          { key: "about", label: "About", route: "/about" },
          { key: "cart", label: "Cart", route: "/cart" },
          { key: "profile", label: "Profile", route: "/account" },
          { key: "faq", label: "FAQ", route: "/faq" },
        ];

        export default function TabBar({
          activeKey,
          defaultActiveKey,
          onChange,
          className = "",
          ariaLabel = "Bottom navigation",
          ...rest
        }: BottomNavProps) {
          const isControlled = activeKey !== undefined;
          const [internalKey, setInternalKey] = useState<BottomNavKey | undefined>(
            (defaultActiveKey ?? ITEMS[0].key) as BottomNavKey
          );
          const currentKey = (isControlled ? activeKey : internalKey) as BottomNavKey;

          const refs = useRef<(HTMLElement | null)[]>([]);
          const { colors } = useTheme()!;

          // Strip locale prefix like "/en" from pathname so "/en/cart" -> "/cart"
          const stripLocalePrefix = (path: string) => {
            const without = path.replace(/^\/[a-z]{2}(?=\/|$)/i, "");
            return without === "" ? "/" : without;
          };

          useEffect(() => {
            if (!isControlled) {
              const computeActiveFromPath = () => {
                if (typeof window === "undefined") return;
                const raw = window.location.pathname || "/";
                const path = stripLocalePrefix(raw);

                const match = ITEMS.find((i) => {
                  if (!i.route) return false;
                  if (i.route === "/") {
                    return path === "/";
                  }
                  return path === i.route || path.startsWith(i.route + "/");
                });

                if (match) {
                  setInternalKey(match.key);
                } else if (defaultActiveKey) {
                  setInternalKey(defaultActiveKey);
                } else {
                  setInternalKey(ITEMS[0].key);
                }
              };

              computeActiveFromPath();
              // update on browser navigation (back/forward)
              window.addEventListener("popstate", computeActiveFromPath);
              return () => window.removeEventListener("popstate", computeActiveFromPath);
            }
            // eslint-disable-next-line react-hooks/exhaustive-deps
          }, [isControlled, defaultActiveKey]);

          const activate = (key: BottomNavKey) => {
            if (!isControlled) setInternalKey(key);
            onChange?.(key);
          };

          const focusIndex = (i: number) => {
            const el = refs.current[i];
            if (el) el.focus();
          };

          const onKeyDown = (e: React.KeyboardEvent<HTMLElement>, idx: number) => {
            if (e.key === "ArrowRight") {
              e.preventDefault();
              focusIndex((idx + 1) % ITEMS.length);
            } else if (e.key === "ArrowLeft") {
              e.preventDefault();
              focusIndex((idx - 1 + ITEMS.length) % ITEMS.length);
            } else if (e.key === "Home") {
              e.preventDefault();
              focusIndex(0);
            } else if (e.key === "End") {
              e.preventDefault();
              focusIndex(ITEMS.length - 1);
            } else if (e.key === "Enter" || e.key === " ") {
              e.preventDefault();
              activate(ITEMS[idx].key);
            }
          };

          return (
            <nav
              role="navigation"
              aria-label={ariaLabel}
              className={`lg:hidden fixed bottom-0 left-0 right-0 flex gap-x-[1px] justify-around items-center bg-[white] rounded-t-[20px] shadow-sm z-50 ${className}`}
              style={{
                paddingLeft: "env(safe-area-inset-left, 8px)",
                paddingRight: "env(safe-area-inset-right, 8px)",
                paddingTop: 16,
                paddingBottom: "calc(env(safe-area-inset-bottom, 8px) + 8px)",
                ...(rest.style || {}),
              }}
              {...rest}
            >
              {ITEMS.map((item, idx) => {
                const selected = item.key === currentKey;
                return (
                  <LocalizedClientLink
                    key={item.key}
                    href={item.route || "#"}
                    ref={(el: HTMLElement | null) => {
                      refs.current[idx] = el;
                    }}
                    role="tab"
                    aria-selected={selected}
                    aria-current={selected ? "page" : undefined}
                    onClick={(e: React.MouseEvent) => {
                      if (!item.route) e.preventDefault();
                      activate(item.key);
                    }}
                    onKeyDown={(e: React.KeyboardEvent<HTMLElement>) => {
                      if (!item.route && (e.key === "Enter" || e.key === " ")) {
                        e.preventDefault();
                        activate(item.key);
                        return;
                      }
                      onKeyDown(e, idx);
                    }}
                    tabIndex={selected ? 0 : -1}
                    title={item.label}
                    className={`flex flex-col items-center gap-1 transition-transform flex-1`}
                    style={{ color: selected ? colors.text : colors.textMuted }}
                  >
                    <span className="inline-flex mb-[9px]" aria-hidden>
                      <span className="w-full h-full" style={{ color: selected ? colors.accentDark : colors.disabled }}>
                        {ICONS[item.key]}
                      </span>
                    </span>
                    <span className="leading-none text-xs mb-[10px]">{item.label}</span>
                    <div
                      className="w-full h-[3px] rounded-full"
                      style={{
                        background: colors.accentDark,
                        opacity: selected ? 1 : 0,
                        transition: "opacity 150ms ease",
                      }}
                    />
                  </LocalizedClientLink>
                );
              })}
            </nav>
          );
        }