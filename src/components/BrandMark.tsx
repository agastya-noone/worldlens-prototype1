import React from 'react';

interface BrandMarkProps {
  size?: number;
  className?: string;
}

export const BrandMark: React.FC<BrandMarkProps> = ({ size = 28, className = '' }) => {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 40 40"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      className={className}
      aria-hidden="true"
    >
      {/* Physical plane frame corners */}
      <path
        d="M8 14V10.5C8 9.11929 9.11929 8 10.5 8H14"
        stroke="#F5F3EE"
        strokeWidth="1.75"
        strokeLinecap="round"
        strokeOpacity="0.88"
      />
      <path
        d="M26 8H29.5C30.8807 8 32 9.11929 32 10.5V14"
        stroke="#F5F3EE"
        strokeWidth="1.75"
        strokeLinecap="round"
        strokeOpacity="0.88"
      />
      <path
        d="M32 26V29.5C32 30.8807 30.8807 32 29.5 32H26"
        stroke="#F5F3EE"
        strokeWidth="1.75"
        strokeLinecap="round"
        strokeOpacity="0.88"
      />
      <path
        d="M14 32H10.5C9.11929 32 8 30.8807 8 29.5V26"
        stroke="#F5F3EE"
        strokeWidth="1.75"
        strokeLinecap="round"
        strokeOpacity="0.88"
      />
      {/* Intersecting aperture rings representing physical + digital layer */}
      <circle
        cx="20"
        cy="20"
        r="8.25"
        stroke="#F5F3EE"
        strokeWidth="1.6"
        strokeOpacity="0.92"
      />
      <circle cx="20" cy="20" r="3.4" fill="#C6F135" />
    </svg>
  );
};
