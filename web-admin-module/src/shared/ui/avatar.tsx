"use client"

import * as React from "react"
import { cn } from "@/shared/utils"

const Avatar = React.forwardRef<HTMLSpanElement, React.HTMLAttributes<HTMLSpanElement>>(({ className, ...props }, ref) => (
  <span ref={ref} className={cn("relative flex size-9 shrink-0 overflow-hidden rounded-full bg-muted", className)} {...props} />
))
Avatar.displayName = "Avatar"

const AvatarImage = React.forwardRef<HTMLImageElement, React.ImgHTMLAttributes<HTMLImageElement>>(({ className, ...props }, ref) => {
  const [hasLoaded, setHasLoaded] = React.useState(false)

  return (
    <>
      {/*
        Avatars are 32-36px and served as remote SVGs (dicebear). next/image refuses
        to optimize SVG without `dangerouslyAllowSVG`, and every avatar host would
        have to be whitelisted in remotePatterns — a plain <img> is the right trade here.
      */}
      {/* eslint-disable-next-line jsx-a11y/alt-text, @next/next/no-img-element */}
      <img
        ref={ref}
        className={cn("absolute inset-0 aspect-square size-full object-cover transition-opacity", hasLoaded ? "opacity-100" : "opacity-0", className)}
        onLoad={() => setHasLoaded(true)}
        {...props}
      />
    </>
  )
})
AvatarImage.displayName = "AvatarImage"

const AvatarFallback = React.forwardRef<HTMLSpanElement, React.HTMLAttributes<HTMLSpanElement>>(
  ({ className, ...props }, ref) => (
    <span
      ref={ref}
      className={cn("absolute inset-0 flex size-full items-center justify-center rounded-full bg-muted text-xs font-medium", className)}
      {...props}
    />
  )
)
AvatarFallback.displayName = "AvatarFallback"

export { Avatar, AvatarFallback, AvatarImage }